class ReviewFeedbackJob < ApplicationJob
  queue_as :default

  FALLBACK_MODEL = "fallback-padrao"
  FALLBACK_SENTIMENT = "indefinido"
  FALLBACK_TEXT = "Olá! Lamentamos que sua experiência não tenha sido satisfatória. " \
                  "Obrigado por compartilhar seu feedback. Nossa equipe vai analisar o ocorrido " \
                  "e entrar em contato para ajudar a resolver a situação."

  def perform(review_id)
    review = Review.includes(outlet: { tenant: :settings }).find(review_id)
    return unless review.detractor? && review.internal_feedback?

    result = generate_response(review.comment)

    suggestion = review.ai_suggestion || review.build_ai_suggestion
    suggestion.update!(
      suggested_text: result.text,
      sentiment_detected: result.sentiment_detected,
      tokens_used: 0,
      model_used: result.model_used
    )

    chat_id = review.outlet.tenant.settings&.telegram_chat_id
    return if chat_id.blank?

    telegram_notifier(chat_id).call(notification_text(review, suggestion))
  rescue StandardError => e
    Rails.logger.warn("Falha no processamento do feedback ##{review_id}: #{e.class}: #{e.message}")
  end

  private

  def generate_response(comment)
    result = ai_responder.call(comment: comment)
    return result if result.success?

    Rails.logger.warn("IA indisponível para feedback: #{result.error}")
    fallback_result
  rescue StandardError => e
    Rails.logger.warn("Erro ao chamar IA para feedback: #{e.class}: #{e.message}")
    fallback_result
  end

  def fallback_result
    GroqResponder::Result.new(
      success?: true,
      text: FALLBACK_TEXT,
      model_used: FALLBACK_MODEL,
      sentiment_detected: FALLBACK_SENTIMENT
    )
  end

  def ai_responder
    GroqResponder.new
  end

  def telegram_notifier(chat_id)
    TelegramNotifier.new(chat_id: chat_id)
  end

  def notification_text(review, suggestion)
    contact = review.customer_contact.presence || "não informado"

    <<~MESSAGE.strip
      🚨 Novo feedback privado no Aprova

      Nota: #{review.rating}/5
      Data: #{I18n.l(review.created_at, format: :short)}
      Comentário: #{review.comment}
      Cliente: #{review.customer_name.presence || "anônimo"}
      WhatsApp: #{contact}

      Sugestão de resposta da IA:
      #{suggestion.suggested_text}
    MESSAGE
  end
end
