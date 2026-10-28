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
end
