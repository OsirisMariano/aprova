require "test_helper"

class Admin::FeedbacksControllerTest < ActionDispatch::IntegrationTest
  setup do
    @tenant, @outlet = create_tenant_with_outlet
    post login_path, params: { email: @tenant.email, password: "senha123" }
  end

  test "lista apenas feedbacks internos pendentes por padrão" do
    internal_pending = Review.create!(
      outlet: @outlet,
      rating: 2,
      action_taken: :internal_feedback,
      comment: "Demorou muito para entregar o pedido",
      status: :pending,
      ip_address: "1.1.1.1"
    )
    internal_replied = Review.create!(
      outlet: @outlet,
      rating: 1,
      action_taken: :internal_feedback,
      comment: "Comida chegou fria e sem tempero",
      status: :replied,
      ip_address: "2.2.2.2"
    )
    Review.create!(
      outlet: @outlet,
      rating: 5,
      action_taken: :redirected_google,
      status: :replied,
      ip_address: "3.3.3.3"
    )

    get admin_feedbacks_path

    assert_response :success
    assert_includes response.body, internal_pending.comment
    assert_not_includes response.body, internal_replied.comment
  end

  test "filtra por status com abas" do
    Review.create!(
      outlet: @outlet,
      rating: 1,
      action_taken: :internal_feedback,
      comment: "Feedback respondido",
      status: :replied,
      ip_address: "4.4.4.4"
    )

    get admin_feedbacks_path(status: :replied)

    assert_response :success
    assert_includes response.body, "Feedback respondido"
    assert_equal "Respondido", css_select("[data-testid='feedback-status']").first.text.strip
  end

  test "selo de status não expõe o valor cru do enum" do
    Review.create!(
      outlet: @outlet,
      rating: 2,
      action_taken: :internal_feedback,
      comment: "Atendimento demorado no caixa",
      status: :pending,
      ip_address: "4.4.9.9"
    )

    get admin_feedbacks_path

    assert_response :success
    assert_select "[data-testid='feedback-status']", text: "Pendente"
    assert_not_includes css_select("[data-testid='feedback-status']").first.text, "pending"
  end

  test "marca como respondido a partir de pendente" do
    feedback = Review.create!(
      outlet: @outlet,
      rating: 2,
      action_taken: :internal_feedback,
      comment: "Precisa de retorno imediato",
      status: :pending,
      ip_address: "5.5.5.5"
    )

    patch admin_feedback_path(feedback), params: { status: :replied }

    assert_redirected_to admin_feedbacks_path(status: :pending)
    feedback.reload
    assert_equal "replied", feedback.status
  end

  test "arquiva feedback pendente" do
    feedback = Review.create!(
      outlet: @outlet,
      rating: 3,
      action_taken: :internal_feedback,
      comment: "Quero registrar minha insatisfação",
      status: :pending,
      ip_address: "6.6.6.6"
    )

    patch admin_feedback_path(feedback), params: { status: :archived }

    assert_redirected_to admin_feedbacks_path(status: :pending)
    feedback.reload
    assert_equal "archived", feedback.status
  end

  test "não permite alterar feedback já finalizado" do
    feedback = Review.create!(
      outlet: @outlet,
      rating: 1,
      action_taken: :internal_feedback,
      comment: "Já foi respondido anteriormente",
      status: :replied,
      ip_address: "7.7.7.7"
    )

    patch admin_feedback_path(feedback), params: { status: :archived }

    assert_redirected_to admin_feedbacks_path
    feedback.reload
    assert_equal "replied", feedback.status
  end

  test "não permite alterar feedback de outro tenant" do
    other_tenant = Tenant.create!(
      name: "Outro Restaurante",
      email: "outro@teste.com",
      password: "senha123",
      password_confirmation: "senha123"
    )
    other_outlet = other_tenant.outlets.create!(
      name: "Unidade Norte",
      slug: "outro-norte",
      google_place_url: "https://g.page/r/outro/review"
    )
    feedback = Review.create!(
      outlet: other_outlet,
      rating: 2,
      action_taken: :internal_feedback,
      comment: "Feedback de outro estabelecimento",
      status: :pending,
      ip_address: "8.8.8.8"
    )

    patch admin_feedback_path(feedback), params: { status: :replied }

    assert_response :not_found
    feedback.reload
    assert_equal "pending", feedback.status
  end

  test "pagina feedbacks em 10 por página e mostra rodapé com intervalo e total" do
    11.times do |i|
      Review.create!(
        outlet: @outlet,
        rating: 2,
        action_taken: :internal_feedback,
        comment: "Feedback pendente numero #{i + 1} com detalhe suficiente",
        status: :pending,
        ip_address: "10.0.0.#{i + 1}",
        created_at: (11 - i).minutes.ago
      )
    end

    get admin_feedbacks_path(status: :pending)

    assert_response :success
    assert_equal 10, css_select("article").size
    assert_includes response.body, "Mostrando"
    assert_includes response.body, "1–10"
    assert_includes response.body, "11"
  end

  test "mostra a segunda página com os itens restantes" do
    11.times do |i|
      Review.create!(
        outlet: @outlet,
        rating: 2,
        action_taken: :internal_feedback,
        comment: "Feedback pendente pagina #{i + 1} com detalhe suficiente",
        status: :pending,
        ip_address: "10.0.1.#{i + 1}",
        created_at: (11 - i).minutes.ago
      )
    end

    get admin_feedbacks_path(status: :pending, page: 2)

    assert_response :success
    assert_equal 1, css_select("article").size
    assert_includes response.body, "11–11"
  end

  test "preserva a aba selecionada na navegação entre páginas" do
    12.times do |i|
      Review.create!(
        outlet: @outlet,
        rating: 1,
        action_taken: :internal_feedback,
        comment: "Feedback respondido nav #{i + 1} com detalhe",
        status: :replied,
        ip_address: "10.0.2.#{i + 1}",
        created_at: (12 - i).minutes.ago
      )
    end

    get admin_feedbacks_path(status: :replied, page: 2)

    assert_response :success
    assert_select "a[href='#{admin_feedbacks_path(status: :replied, page: 1)}']", text: "Anterior"
  end

  test "clampa page inválida para primeira página" do
    Review.create!(
      outlet: @outlet,
      rating: 2,
      action_taken: :internal_feedback,
      comment: "Único feedback para teste de clamp",
      status: :pending,
      ip_address: "10.0.3.1"
    )

    [ "", "abc", "0", "-1" ].each do |invalid|
      get admin_feedbacks_path(status: :pending, page: invalid)

      assert_response :success
      assert_includes response.body, "Único feedback para teste de clamp"
    end
  end

  test "clampa page além da última para a última página válida" do
    11.times do |i|
      Review.create!(
        outlet: @outlet,
        rating: 2,
        action_taken: :internal_feedback,
        comment: "Feedback pagina alta numero #{i + 1} detalhe",
        status: :pending,
        ip_address: "10.0.4.#{i + 1}",
        created_at: (11 - i).minutes.ago
      )
    end

    get admin_feedbacks_path(status: :pending, page: 999)

    assert_response :success
    assert_equal 1, css_select("article").size
    assert_includes response.body, "11–11"
  end

  test "mantém contadores das abas com total real independente da página" do
    12.times do |i|
      Review.create!(
        outlet: @outlet,
        rating: 2,
        action_taken: :internal_feedback,
        comment: "Feedback contador numero #{i + 1} com detalhe",
        status: :pending,
        ip_address: "10.0.5.#{i + 1}",
        created_at: (12 - i).minutes.ago
      )
    end

    get admin_feedbacks_path(status: :pending, page: 2)

    assert_response :success
    assert_select "a[href='#{admin_feedbacks_path(status: :pending)}'] span", text: "12"
  end

  test "ao responder último item da última página redireciona para página válida" do
    11.times do |i|
      Review.create!(
        outlet: @outlet,
        rating: 2,
        action_taken: :internal_feedback,
        comment: "Feedback transicao numero #{i + 1} com detalhe",
        status: :pending,
        ip_address: "10.0.6.#{i + 1}",
        created_at: (11 - i).minutes.ago
      )
    end

    page2_feedback = Review.where(outlet: @outlet, status: :pending).order(created_at: :desc, id: :desc).offset(10).first

    patch admin_feedback_path(page2_feedback), params: { status: :replied, return_status: :pending, page: 2 }

    assert_redirected_to admin_feedbacks_path(status: :pending, page: "2")
    follow_redirect!
    assert_response :success
    assert_equal 10, css_select("article").size
    assert_includes response.body, "1–10"
  end

  test "estado vazio não mostra rodapé de paginação" do
    get admin_feedbacks_path(status: :archived)

    assert_response :success
    assert_includes response.body, "Nenhum feedback nesta aba."
    assert_not_includes response.body, "Mostrando"
    assert_not_includes response.body, "Próximas"
  end

  test "ordenação estável por created_at desc e id desc evita duplicação entre páginas" do
    fixed_time = Time.zone.parse("2026-03-10 12:00:00")
    12.times do |i|
      Review.create!(
        outlet: @outlet,
        rating: 2,
        action_taken: :internal_feedback,
        comment: "Feedback ordenacao estavel #{format('%02d', i + 1)} texto",
        status: :pending,
        ip_address: "10.0.7.#{i + 1}",
        created_at: fixed_time
      )
    end

    get admin_feedbacks_path(status: :pending, page: 1)
    assert_response :success
    page1 = response.body.scan(/Feedback ordenacao estavel \d+ texto/)

    get admin_feedbacks_path(status: :pending, page: 2)
    assert_response :success
    page2 = response.body.scan(/Feedback ordenacao estavel \d+ texto/)

    assert_equal 10, page1.size
    assert_equal 2, page2.size
    assert_empty(page1 & page2)
    assert_equal 12, (page1 + page2).uniq.size
  end
end
