require "net/http"
require "json"

class TelegramNotifier
  Result = Struct.new(:success?, :status, :error, :response_body, keyword_init: true)

  API_HOST = "api.telegram.org"
  OPEN_TIMEOUT = 5
  READ_TIMEOUT = 10

  def initialize(token: ENV["TELEGRAM_BOT_TOKEN"], chat_id:, http_client: Net::HTTP)
    @token = token.to_s.strip
    @chat_id = chat_id.to_s.strip
    @http_client = http_client
  end

  def call(text)
    return disabled_result if disabled?

    uri = URI::HTTPS.build(
      host: API_HOST,
      path: "/bot#{@token}/sendMessage"
    )
    request = Net::HTTP::Post.new(uri)
    request["Content-Type"] = "application/json"
    request.body = JSON.generate(chat_id: @chat_id, text: text.to_s)

    response = perform_request(uri, request)
    body = response.body.to_s

    if response.is_a?(Net::HTTPSuccess) && telegram_success?(body)
      Result.new(success?: true, status: response.code.to_i, response_body: body)
    else
      Result.new(
        success?: false,
        status: response.code.to_i,
        error: "Telegram API rejeitou a mensagem",
        response_body: body
      )
    end
  rescue StandardError => e
    Rails.logger.warn("Falha ao enviar mensagem para o Telegram: #{e.class}: #{e.message}")
    Result.new(success?: false, error: e.message)
  end

  private

  def disabled?
    @token.empty? || @chat_id.empty?
  end

  def disabled_result
    Result.new(success?: false, error: "Telegram não configurado")
  end

  def perform_request(uri, request)
    @http_client.start(
      uri.host,
      uri.port,
      use_ssl: true,
      open_timeout: OPEN_TIMEOUT,
      read_timeout: READ_TIMEOUT
    ) { |http| http.request(request) }
  end

  def telegram_success?(body)
    JSON.parse(body).fetch("ok", false)
  rescue JSON::ParserError, KeyError
    false
  end
end
