require "test_helper"

class TelegramNotifierTest < ActiveSupport::TestCase
  class SuccessfulResponse
    attr_reader :body, :code

    def initialize
      @body = JSON.generate("ok" => true, "result" => { "message_id" => 123 })
      @code = "200"
    end

    def is_a?(klass)
      klass == Net::HTTPSuccess || super
    end
  end

  class FailedResponse
    attr_reader :body, :code

    def initialize
      @body = JSON.generate("ok" => false, "description" => "chat not found")
      @code = "400"
    end

    def is_a?(klass)
      klass == Net::HTTPBadRequest || super
    end
  end

  class FakeHttp
    attr_reader :host, :port, :options, :captured_request

    def initialize(response)
      @response = response
    end

    def start(host, port, **options)
      @host = host
      @port = port
      @options = options
      yield self
    end

    def request(request)
      @captured_request = request
      @response
    end
  end

  class NeverCalledHttp
    def start(*)
      raise "A API não deveria ser chamada"
    end
  end

  test "envia mensagem para o Telegram com chat_id e texto" do
    http = FakeHttp.new(SuccessfulResponse.new)
    notifier = TelegramNotifier.new(token: "token-demo", chat_id: "123456", http_client: http)

    result = notifier.call("Nova avaliação recebida")

    assert result.success?
    assert_equal 200, result.status
    assert_equal "api.telegram.org", http.host
    assert_equal 443, http.port
    assert_equal true, http.options[:use_ssl]
    assert_equal({ "chat_id" => "123456", "text" => "Nova avaliação recebida" }, JSON.parse(http.captured_request.body))
    assert_equal "/bottoken-demo/sendMessage", http.captured_request.path
  end

  test "não chama a API quando token ou chat_id não estão configurados" do
    http = NeverCalledHttp.new
    notifier = TelegramNotifier.new(token: "", chat_id: "123456", http_client: http)

    result = notifier.call("Mensagem não enviada")

    assert_not result.success?
    assert_equal "Telegram não configurado", result.error
  end

  test "retorna falha quando a API rejeita a mensagem" do
    http = FakeHttp.new(FailedResponse.new)
    notifier = TelegramNotifier.new(token: "token-demo", chat_id: "123456", http_client: http)

    result = notifier.call("Mensagem")

    assert_not result.success?
    assert_equal 400, result.status
    assert_equal "Telegram API rejeitou a mensagem", result.error
  end

  test "captura erro de rede sem propagar exceção" do
    http = Object.new
    def http.start(*)
      raise Timeout::Error, "tempo esgotado"
    end

    notifier = TelegramNotifier.new(token: "token-demo", chat_id: "123456", http_client: http)
    result = notifier.call("Mensagem")

    assert_not result.success?
    assert_equal "tempo esgotado", result.error
  end
end
