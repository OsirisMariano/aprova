class ReviewFeedbackJob < ApplicationJob
  queue_as :default

  def perform(review_id)
    review = Review.includes(outlet: { tenant: :settings }).find(review_id)
    return unless review.detractor? && review.internal_feedback?

    result = ai_responder.call(comment: review.comment)
    return unless result.success?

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
  end

  private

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
