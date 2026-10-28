require "test_helper"

class HealthControllerTest < ActionDispatch::IntegrationTest
  test "GET /health retorna 200 e confirma conexão com SQLite em HTML" do
    get healthcheck_path
    assert_response :success
    assert_includes response.body, "Aprova Healthcheck"
    assert_includes response.body, "connected"
  end

  test "GET /health.json retorna payload JSON confirmando conexão com SQLite" do
    get healthcheck_path(format: :json)
    assert_response :success

    json = JSON.parse(response.body)
    assert_equal "ok", json["status"]
    assert_equal "connected", json["database"]
    assert_equal "SQLite", json["adapter"]
  end
end
