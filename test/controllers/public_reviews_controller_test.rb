require "test_helper"

class PublicReviewsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @tenant, @outlet = create_tenant_with_outlet(
      {},
      {
        name: "Pizzaria Centro",
        slug: "pizzaria-centro",
        logo_url: "https://example.com/logo.png"
      }
    )
  end

  test "GET /r/:slug exibe a página mobile de avaliação com dados da unidade e 5 estrelas" do
    get public_review_path(@outlet.slug)

    assert_response :success
    assert_includes response.body, @outlet.tenant.name
    assert_includes response.body, @outlet.name
    assert_includes response.body, "Como foi sua experiência hoje?"
    (1..5).each do |star|
      assert_select "button[data-star='#{star}']", 1
    end
  end

  test "GET /r/:slug registra o escaneamento na tabela accesses com IP e user_agent" do
    assert_difference -> { @outlet.accesses.count }, 1 do
      get "/r/#{@outlet.slug}", headers: { "User-Agent" => "TestMobileBrowser/1.0" }
    end

    access = @outlet.accesses.last
    assert_not_nil access.ip_address
    assert_equal "TestMobileBrowser/1.0", access.user_agent
  end

  test "GET /r/:slug retorna 404 quando o slug não existe" do
    get public_review_path("slug-inexistente")
    assert_response :not_found
  end

  test "POST /r/:slug/rate com 4 ou 5 estrelas salva review redirected_google e redireciona ao Google" do
    [ 4, 5 ].each_with_index do |rating, idx|
      assert_difference -> { @outlet.reviews.redirected_google.count }, 1 do
        post rate_public_review_path(@outlet.slug), params: { rating: rating },
             headers: { "REMOTE_ADDR" => "10.0.0.#{10 + idx}" }
      end

      assert_redirected_to @outlet.google_place_url
      review = @outlet.reviews.last
      assert_equal rating, review.rating
      assert_equal "redirected_google", review.action_taken
    end
  end

  test "POST /r/:slug/rate com 1, 2 ou 3 estrelas exibe tela de feedback privado com WhatsApp opcional" do
    [ 1, 2, 3 ].each do |rating|
      assert_no_difference -> { @outlet.reviews.count } do
        post rate_public_review_path(@outlet.slug), params: { rating: rating }
      end

      assert_response :success
      assert_includes response.body, "Puxa, lamentamos! Conte-nos o que aconteceu para podermos melhorar."
      assert_select "textarea[name='review[comment]']", 1
      assert_select "input[name='review[customer_contact]']", 1
      assert_includes response.body, "Enviar Feedback Privado"
    end
  end

  test "POST /r/:slug/rate com nota inválida redireciona de volta para a avaliação" do
    assert_no_difference -> { @outlet.reviews.count } do
      post rate_public_review_path(@outlet.slug), params: { rating: 9 }
    end

    assert_redirected_to public_review_path(@outlet.slug)
  end
end
