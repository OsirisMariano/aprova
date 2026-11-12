require "test_helper"

class ReviewTest < ActiveSupport::TestCase
  setup do
    @tenant, @outlet = create_tenant_with_outlet
  end

  def build_review(attrs = {})
    @outlet.reviews.build({ rating: 5, action_taken: "redirected_google" }.merge(attrs))
  end

  # --- Regra central: direcionamento por nota (PRD §4.1) ---

  test "nota 4 e 5 são promotoras" do
    assert build_review(rating: 5).promoter?
    assert build_review(rating: 4).promoter?
    assert_not build_review(rating: 3).promoter?
    assert_not build_review(rating: nil).promoter?
  end

  test "nota 1, 2 e 3 são detratoras" do
    assert build_review(rating: 3).detractor?
    assert build_review(rating: 2).detractor?
    assert build_review(rating: 1).detractor?
    assert_not build_review(rating: 4).detractor?
    assert_not build_review(rating: nil).detractor?
  end

  test "coerência rígida entre nota e action_taken (PRD §4.1)" do
    assert_not build_review(rating: 1, action_taken: "redirected_google").valid?
    assert_not build_review(rating: 3, action_taken: "redirected_google").valid?
    assert_not build_review(rating: 4, action_taken: "internal_feedback", comment: "Muito bom atendimento").valid?
    assert_not build_review(rating: 5, action_taken: "internal_feedback", comment: "Excelente experiência").valid?
  end

  # --- Rating ---

  test "rating aceita apenas inteiros de 1 a 5" do
    assert build_review(rating: 1, action_taken: "internal_feedback", comment: "Comentário válido com mais de 10 chars").valid?
    assert build_review(rating: 5, action_taken: "redirected_google").valid?

    assert_not build_review(rating: 0).valid?
    assert_not build_review(rating: 6).valid?
    assert_not build_review(rating: 3.5).valid?
    assert_not build_review(rating: nil).valid?
  end

  # --- Comentário (PRD §4.2.3) ---

  test "comentário aceita até 1.000 caracteres" do
    assert build_review(action_taken: "internal_feedback", rating: 2,
                        comment: "a" * 1_000).valid?
  end

  test "comentário acima de 1.000 caracteres é inválido" do
    review = build_review(action_taken: "internal_feedback", rating: 2, comment: "a" * 1_001)
    assert_not review.valid?
    assert_includes review.errors[:comment], "is too long (maximum is 1000 characters)"
  end

  test "feedback privado exige comentário" do
    review = build_review(action_taken: "internal_feedback", rating: 2)
    assert_not review.valid?
    assert_includes review.errors[:comment], "é obrigatório no feedback privado"
  end

  test "feedback privado exige no mínimo 10 caracteres" do
    review = build_review(action_taken: "internal_feedback", rating: 2, comment: "curto")
    assert_not review.valid?
    assert_includes review.errors[:comment], "deve ter no mínimo 10 caracteres"
  end

  test "redirecionamento ao Google não exige comentário" do
    assert build_review(rating: 5, action_taken: "redirected_google").valid?
  end

  # --- Status e action_taken ---

  test "status padrão é pending" do
    assert_equal "pending", build_review.status
  end

  test "status aceita pending, replied e archived" do
    %w[pending replied archived].each do |status|
      assert build_review(status: status).valid?, "status #{status} deveria ser válido"
    end
  end

  test "status inválido é rejeitado" do
    assert_not build_review(status: "cancelado").valid?
  end

  test "status_label traduz o enum para o painel" do
    assert_equal "Pendente", build_review(status: :pending).status_label
    assert_equal "Respondido", build_review(status: :replied).status_label
    assert_equal "Arquivado", build_review(status: :archived).status_label
  end

  test "STATUS_LABELS cobre todos os status do enum" do
    assert_equal Review::STATUSES.sort, Review::STATUS_LABELS.keys.sort
  end

  test "action_taken aceita apenas redirected_google e internal_feedback" do
    assert build_review(action_taken: "redirected_google").valid?
    assert build_review(action_taken: "internal_feedback", rating: 2, comment: "Atendimento lento").valid?
    assert_not build_review(action_taken: "outro").valid?
  end

  # --- Persistência e contato ---

  test "avaliação é persistida com o contato opcional em dígitos" do
    review = build_review(rating: 2, action_taken: "internal_feedback",
                          comment: "Demorou muito para chegar",
                          customer_contact: "5511999999999")
    assert review.save
    assert_equal "5511999999999", review.reload.customer_contact
  end

  test "avaliação pode ser anônima" do
    review = build_review(rating: 1, action_taken: "internal_feedback", comment: "Não gostei da experiência")
    assert review.save
    assert_nil review.customer_contact
  end
end
