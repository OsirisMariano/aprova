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
end
