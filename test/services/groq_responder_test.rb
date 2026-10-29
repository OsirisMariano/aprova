require "test_helper"

class GroqResponderTest < ActiveSupport::TestCase
  setup do
    @responder = GroqResponder.new
  end

  test "gera resposta empática simulada sem chamar API externa" do
    result = @responder.call(comment: "A pizza chegou fria e o atendimento demorou.")

    assert result.success?
    assert_equal "simulated-llama3", result.model_used
    assert_equal "frustrado", result.sentiment_detected
    assert_includes result.text, "Lamentamos"
    assert_includes result.text, "pizza chegou fria"
  end

  test "identifica relato crítico na resposta simulada" do
    result = @responder.call(comment: "Tive uma alergia e isso foi perigoso.")

    assert result.success?
    assert_equal "critico", result.sentiment_detected
  end

  test "retorna falha para comentário vazio" do
    result = @responder.call(comment: "  ")

    assert_not result.success?
    assert_equal "Comentário não informado", result.error
  end

  test "não depende de GROQ_API_KEY para gerar a resposta simulada" do
    original_key = ENV.delete("GROQ_API_KEY")

    result = @responder.call(comment: "Gostaria de registrar uma reclamação sobre o atendimento.")

    assert result.success?
  ensure
    ENV["GROQ_API_KEY"] = original_key if original_key
  end
end
