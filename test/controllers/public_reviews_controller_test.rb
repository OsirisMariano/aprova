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
    assert_select "fieldset legend", text: "Escolha uma nota de 1 a 5 estrelas"
    assert_select "label.rating-star", 5

    (1..5).each do |star|
      assert_select "input[type='radio'][name='rating'][value='#{star}']", 1
    end

    assert_includes response.body, "Avaliar no Google"
    assert_includes response.body, "Continuar para o feedback"
    assert_select "form[data-rating-state='idle']", 1
    assert_select "fieldset[aria-describedby='rating_error']", 1
    assert_select "p[data-rating-target='hint'][data-promoter-copy]", 1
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

  test "POST /r/:slug/feedback salva review internal_feedback com status pending e normaliza WhatsApp" do
    assert_enqueued_jobs 1, only: ReviewFeedbackJob do
      assert_difference -> { @outlet.reviews.internal_feedback.count }, 1 do
        post feedback_public_review_path(@outlet.slug), params: {
          review: {
            rating: 2,
            comment: "A comida demorou bastante e chegou fria.",
            customer_name: "João",
            customer_contact: "(11) 98765-4321"
          }
        }, headers: { "REMOTE_ADDR" => "10.0.0.50" }
      end
    end

    assert_redirected_to thank_you_public_review_path(@outlet.slug)
    follow_redirect!
    assert_response :success
    assert_includes response.body, "Sua mensagem foi enviada diretamente para a gerência/diretoria"

    review = @outlet.reviews.last
    assert_equal 2, review.rating
    assert_equal "internal_feedback", review.action_taken
    assert_equal "pending", review.status
    assert_equal "5511987654321", review.customer_contact
    assert_equal "João", review.customer_name
  end

  test "POST /r/:slug/feedback aceita envio anônimo sem WhatsApp" do
    assert_difference -> { @outlet.reviews.internal_feedback.count }, 1 do
      post feedback_public_review_path(@outlet.slug), params: {
        review: {
          rating: 1,
          comment: "Atendimento deixou muito a desejar hoje.",
          customer_name: "",
          customer_contact: ""
        }
      }, headers: { "REMOTE_ADDR" => "10.0.0.51" }
    end

    review = @outlet.reviews.last
    assert_nil review.customer_contact
    assert_equal "pending", review.status
  end

  test "POST /r/:slug/feedback rejeita comentário menor que 10 caracteres ou maior que 1000" do
    assert_no_difference -> { @outlet.reviews.count } do
      post feedback_public_review_path(@outlet.slug), params: {
        review: { rating: 2, comment: "curto" }
      }
    end
    assert_response :unprocessable_entity

    assert_no_difference -> { @outlet.reviews.count } do
      post feedback_public_review_path(@outlet.slug), params: {
        review: { rating: 2, comment: "a" * 1001 }
      }
    end
    assert_response :unprocessable_entity
  end

  test "rate limit bloqueia segundo envio do mesmo IP na mesma unidade dentro de 15 minutos" do
    ip = "203.0.113.10"

    assert_difference -> { @outlet.reviews.count }, 1 do
      post feedback_public_review_path(@outlet.slug), params: {
        review: { rating: 2, comment: "Primeira reclamação válida para este IP." }
      }, headers: { "REMOTE_ADDR" => ip }
    end

    # Tentativa de segundo envio de feedback privado em menos de 15 min
    assert_no_difference -> { @outlet.reviews.count } do
      post feedback_public_review_path(@outlet.slug), params: {
        review: { rating: 1, comment: "Tentativa de flood da mesma pessoa." }
      }, headers: { "REMOTE_ADDR" => ip }
    end
    assert_redirected_to public_review_path(@outlet.slug)
    follow_redirect!
    assert_includes response.body, "Tente novamente em 15 minutos"

    # Tentativa de avaliação promotora pelo mesmo IP dentro de 15 min também é bloqueada
    assert_no_difference -> { @outlet.reviews.count } do
      post rate_public_review_path(@outlet.slug), params: { rating: 5 },
           headers: { "REMOTE_ADDR" => ip }
    end
    assert_redirected_to public_review_path(@outlet.slug)
  end

  test "rate limit permite novo envio após 15 minutos ou em outra unidade" do
    ip = "203.0.113.20"
    @outlet.reviews.create!(
      rating: 5,
      action_taken: "redirected_google",
      ip_address: ip,
      created_at: 16.minutes.ago
    )

    # Após 15 minutos, o mesmo IP pode enviar novamente
    assert_difference -> { @outlet.reviews.count }, 1 do
      post rate_public_review_path(@outlet.slug), params: { rating: 4 },
           headers: { "REMOTE_ADDR" => ip }
    end

    # Em outra unidade, o mesmo IP pode enviar imediatamente
    outra_unidade = @tenant.outlets.create!(
      name: "Unidade Jardins",
      slug: "pizzaria-jardins",
      google_place_url: "https://g.page/r/jardins/review"
    )

    assert_difference -> { outra_unidade.reviews.count }, 1 do
      post rate_public_review_path(outra_unidade.slug), params: { rating: 5 },
           headers: { "REMOTE_ADDR" => ip }
    end
  end
end
