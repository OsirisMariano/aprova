require "test_helper"

class Admin::FeedbacksControllerTest < ActionDispatch::IntegrationTest
  setup do
    @tenant, @outlet = create_tenant_with_outlet
    post login_path, params: { email: @tenant.email, password: "senha123" }
  end

  test "caixa de entrada exige login" do
    delete logout_path
    get admin_feedbacks_path
    assert_redirected_to login_path
  end

  test "lista apenas feedbacks internos pendentes do próprio tenant" do
    feedback = @outlet.reviews.create!(
      rating: 2,
      action_taken: "internal_feedback",
      status: "pending",
      comment: "Demorou muito para atender o pedido",
      customer_contact: "5511998765432",
      ip_address: "10.0.0.1"
    )
    feedback.create_ai_suggestion!(suggested_text: "Peça desculpas e ofereça solução.", sentiment_detected: "frustrated", tokens_used: 10, model_used: "llama-3")

    outro_tenant = Tenant.create!(name: "Outro", email: "outro@aprova.test", password: "senha123")
    outra_unidade = outro_tenant.outlets.create!(name: "Outra unidade", slug: "outra-unidade", google_place_url: "https://g.page/r/outra/review")
    outra_unidade.reviews.create!(rating: 1, action_taken: "internal_feedback", status: "pending", comment: "Muito insatisfeito com o atendimento", ip_address: "192.168.1.2")

    get admin_feedbacks_path
    assert_response :success
    assert_includes response.body, "Demorou muito para atender o pedido"
    assert_includes response.body, "Peça desculpas e ofereça solução."
    assert_includes response.body, "Copiar sugestão da IA"
    assert_includes response.body, "Responder via WhatsApp"
    assert_includes response.body, "wa.me/5511998765432"
    assert_not_includes response.body, "Muito insatisfeito com o atendimento"
  end

  test "nao exibe botao marcar como respondido" do
    @outlet.reviews.create!(
      rating: 1,
      action_taken: "internal_feedback",
      status: "pending",
      comment: "Comida fria na entrega",
      customer_contact: nil,
      ip_address: "10.0.0.9"
    )

    get admin_feedbacks_path
    assert_response :success
    assert_not_includes response.body, "Marcar como respondido"
  end

  test "exibe botoes mesmo sem sugestao da IA e usa whatsapp com fallback" do
    @outlet.reviews.create!(
      rating: 1,
      action_taken: "internal_feedback",
      status: "pending",
      comment: "Atendimento muito demorado",
      customer_contact: "5511987654321",
      ip_address: "10.0.0.10"
    )

    get admin_feedbacks_path
    assert_response :success
    assert_includes response.body, "Copiar sugestão da IA"
    assert_includes response.body, "Responder via WhatsApp"
    assert_includes response.body, "wa.me/5511987654321"
  end

  test "nao lista feedbacks ja respondidos ou arquivados" do
    @outlet.reviews.create!(
      rating: 2,
      action_taken: "internal_feedback",
      status: "replied",
      comment: "Feedback ja tratado",
      customer_contact: "5511976543210",
      ip_address: "10.0.0.11"
    )
    @outlet.reviews.create!(
      rating: 3,
      action_taken: "internal_feedback",
      status: "archived",
      comment: "Feedback arquivado",
      customer_contact: "5511965432109",
      ip_address: "10.0.0.12"
    )

    get admin_feedbacks_path
    assert_response :success
    assert_not_includes response.body, "Feedback ja tratado"
    assert_not_includes response.body, "Feedback arquivado"
  end
end
