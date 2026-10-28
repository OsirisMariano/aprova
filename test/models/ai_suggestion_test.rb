require "test_helper"

class AiSuggestionTest < ActiveSupport::TestCase
  setup do
    @tenant, @outlet = create_tenant_with_outlet
    @review = @outlet.reviews.create!(rating: 2, action_taken: "internal_feedback",
                                      comment: "O pedido chegou errado")
  end

  def build_suggestion(attrs = {})
    AiSuggestion.new({
      review: @review,
      suggested_text: "Sentimos muito pelo ocorrido, podemos resolver?",
      model_used: "llama-3.1-8b-instant",
      tokens_used: 120
    }.merge(attrs))
  end

  test "sugestão válida é persistida" do
    assert build_suggestion.save
  end

  test "é 1:1 com a avaliação" do
    build_suggestion.save!

    duplicada = build_suggestion(suggested_text: "Outra sugestão")
    assert_not duplicada.valid?
    assert_includes duplicada.errors[:review_id], "has already been taken"
  end

  test "texto sugerido é obrigatório" do
    assert_not build_suggestion(suggested_text: "").valid?
  end

  test "modelo utilizado é obrigatório" do
    assert_not build_suggestion(model_used: "").valid?
  end

  test "tokens_used não pode ser negativo" do
    assert_not build_suggestion(tokens_used: -1).valid?
    assert build_suggestion(tokens_used: 0).valid?
  end

  test "avaliação expõe a sugestão gerada" do
    sugestao = build_suggestion
    sugestao.save!

    assert_equal sugestao, @review.reload.ai_suggestion
  end
end
