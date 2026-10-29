require "test_helper"

class ReviewFeedbackJobTest < ActiveJob::TestCase
  class SuccessfulResponder
    def call(comment:)
      GroqResponder::Result.new(
        success?: true,
        text: "Resposta empática simulada",
        model_used: "simulated-llama3",
        sentiment_detected: "frustrado"
      )
    end
  end

  class SuccessfulNotifier
    attr_reader :chat_id, :text

    def initialize(chat_id:)
      @chat_id = chat_id
    end

    def call(text)
      @text = text
      TelegramNotifier::Result.new(success?: true, status: 200)
    end
  end

  class NeverCalledNotifier
    def call(*)
      raise "Telegram não deveria ser chamado"
    end
  end

  class FailedResponder
    def initialize(raises: false)
      @raises = raises
    end

    def call(comment:)
      raise Timeout::Error, "serviço de IA indisponível" if @raises

      GroqResponder::Result.new(success?: false, error: "resposta simulada indisponível")
    end
  end

  class FailingNotifier
    def call(*)
      raise Timeout::Error, "Telegram indisponível"
    end
  end

  class TestReviewFeedbackJob < ReviewFeedbackJob
    def initialize(responder:, notifier:)
      @responder = responder
      @notifier = notifier
    end

    private

    def ai_responder
      @responder
    end

    def telegram_notifier(_chat_id)
      @notifier
    end
  end

  setup do
    @tenant, @outlet = create_tenant_with_outlet
    @tenant.create_settings!(telegram_chat_id: "123456")
    @review = @outlet.reviews.create!(
      rating: 2,
      action_taken: "internal_feedback",
      comment: "O atendimento demorou muito hoje.",
      customer_name: "Maria",
      customer_contact: "5511999999999",
      ip_address: "192.0.2.10"
    )
  end

  test "gera sugestão, salva ai_suggestion e envia alerta ao Telegram" do
    notifier = SuccessfulNotifier.new(chat_id: "123456")
    job = TestReviewFeedbackJob.new(responder: SuccessfulResponder.new, notifier: notifier)

    assert_difference -> { AiSuggestion.count }, 1 do
      job.perform(@review.id)
    end

    suggestion = @review.reload.ai_suggestion
    assert_equal "Resposta empática simulada", suggestion.suggested_text
    assert_equal "simulated-llama3", suggestion.model_used
    assert_equal "frustrado", suggestion.sentiment_detected
    assert_equal "123456", notifier.chat_id
    assert_includes notifier.text, "Nota: 2/5"
    assert_includes notifier.text, "O atendimento demorou muito hoje."
    assert_includes notifier.text, "Resposta empática simulada"
  end

  test "não processa review promotora" do
    promoter = @outlet.reviews.create!(
      rating: 5,
      action_taken: "redirected_google",
      ip_address: "192.0.2.11"
    )

    assert_no_difference -> { AiSuggestion.count } do
      ReviewFeedbackJob.perform_now(promoter.id)
    end
  end

  test "não envia Telegram quando tenant não tem chat_id, mas mantém sugestão" do
    @tenant.settings.update!(telegram_chat_id: nil)

    notifier = NeverCalledNotifier.new
    job = TestReviewFeedbackJob.new(responder: SuccessfulResponder.new, notifier: notifier)

    assert_difference -> { AiSuggestion.count }, 1 do
      job.perform(@review.id)
    end

    assert @review.reload.ai_suggestion.present?
  end

  test "não duplica ai_suggestion ao reprocessar o mesmo review" do
    notifier = SuccessfulNotifier.new(chat_id: "123456")
    job = TestReviewFeedbackJob.new(responder: SuccessfulResponder.new, notifier: notifier)
    job.perform(@review.id)
    assert_no_difference -> { AiSuggestion.count } do
      job.perform(@review.id)
    end

    assert_not_nil @review.reload.ai_suggestion
  end

  test "usa mensagem padrão quando a IA retorna falha e ainda envia Telegram" do
    notifier = SuccessfulNotifier.new(chat_id: "123456")
    job = TestReviewFeedbackJob.new(responder: FailedResponder.new, notifier: notifier)

    job.perform(@review.id)

    suggestion = @review.reload.ai_suggestion
    assert_equal ReviewFeedbackJob::FALLBACK_MODEL, suggestion.model_used
    assert_equal ReviewFeedbackJob::FALLBACK_SENTIMENT, suggestion.sentiment_detected
    assert_equal ReviewFeedbackJob::FALLBACK_TEXT, suggestion.suggested_text
    assert_includes notifier.text, ReviewFeedbackJob::FALLBACK_TEXT
  end

  test "usa mensagem padrão quando a IA lança exceção" do
    notifier = SuccessfulNotifier.new(chat_id: "123456")
    job = TestReviewFeedbackJob.new(responder: FailedResponder.new(raises: true), notifier: notifier)

    assert_nothing_raised { job.perform(@review.id) }

    assert_equal ReviewFeedbackJob::FALLBACK_MODEL, @review.reload.ai_suggestion.model_used
  end

  test "não propaga falha do Telegram depois de salvar a sugestão" do
    job = TestReviewFeedbackJob.new(responder: SuccessfulResponder.new, notifier: FailingNotifier.new)

    assert_nothing_raised { job.perform(@review.id) }
    assert_equal "simulated-llama3", @review.reload.ai_suggestion.model_used
  end
end
