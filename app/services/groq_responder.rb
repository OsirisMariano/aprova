class GroqResponder
  Result = Struct.new(:success?, :text, :model_used, :sentiment_detected, :error, keyword_init: true)

  SIMULATED_MODEL = "simulated-llama3"

  def call(comment:)
    normalized_comment = comment.to_s.strip
    return failure("Comentário não informado") if normalized_comment.empty?

    Result.new(
      success?: true,
      text: simulated_response(normalized_comment),
      model_used: SIMULATED_MODEL,
      sentiment_detected: detect_sentiment(normalized_comment)
    )
  rescue StandardError => e
    Result.new(success?: false, error: e.message)
  end

  private

  def simulated_response(comment)
    "Olá! Lamentamos que sua experiência não tenha saído como esperado. " \
      "Agradecemos por compartilhar o ocorrido (#{comment.truncate(120)}) e " \
      "vamos analisar o caso com nossa equipe para melhorar nosso atendimento."
  end

  def detect_sentiment(comment)
    critical_terms = %w[alergia perigoso grave segurança machucou]
    frustrated_terms = %w[demora demorou atraso atrasou frio fria ruim péssimo péssima]

    downcased_comment = comment.downcase
    return "critico" if critical_terms.any? { |term| downcased_comment.include?(term) }
    return "frustrado" if frustrated_terms.any? { |term| downcased_comment.include?(term) }

    "negativo"
  end

  def failure(message)
    Result.new(success?: false, error: message)
  end
end
