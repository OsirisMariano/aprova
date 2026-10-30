require "test_helper"

class Admin::SettingsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @tenant, @outlet = create_tenant_with_outlet
    post login_path, params: { email: @tenant.email, password: "senha123" }
  end

  test "tela de configurações exige login" do
    delete logout_path
    get admin_settings_path
    assert_redirected_to login_path
  end

  test "exibe unidades próprias e campo do Telegram" do
    get admin_settings_path
    assert_response :success
    assert_includes response.body, @outlet.name
    assert_includes response.body, @outlet.google_place_url
    assert_select "input[name=?]", "tenant_setting[telegram_chat_id]"
  end

  test "salva chat_id do Telegram nas configurações do tenant" do
    patch admin_settings_path, params: { tenant_setting: { telegram_chat_id: "-1009876543210" } }

    assert_redirected_to admin_settings_path
    assert_equal "-1009876543210", @tenant.reload.settings.telegram_chat_id
  end

  test "rejeita chat_id acima do limite" do
    patch admin_settings_path, params: { tenant_setting: { telegram_chat_id: "a" * 51 } }
    assert_response :unprocessable_entity
  end

  test "permite editar nome e URL do Google da própria unidade" do
    patch admin_outlet_path(@outlet), params: {
      outlet: {
        name: "Unidade Centro Atualizada",
        google_place_url: "https://g.page/r/nova-unidade/review"
      }
    }

    assert_redirected_to admin_settings_path
    @outlet.reload
    assert_equal "Unidade Centro Atualizada", @outlet.name
    assert_equal "https://g.page/r/nova-unidade/review", @outlet.google_place_url
  end

  test "não permite editar unidade de outro tenant" do
    outro_tenant = Tenant.create!(name: "Outro negócio", email: "outro@aprova.test", password: "senha123")
    outra_unidade = outro_tenant.outlets.create!(
      name: "Unidade de outro tenant",
      slug: "unidade-outro-tenant",
      google_place_url: "https://g.page/r/outra/review"
    )

    patch admin_outlet_path(outra_unidade), params: { outlet: { name: "Tentativa indevida" } }
    assert_response :not_found
    assert_equal "Unidade de outro tenant", outra_unidade.reload.name
  end

  test "rejeita URL inválida do Google" do
    patch admin_outlet_path(@outlet), params: { outlet: { google_place_url: "javascript:alert(1)" } }
    assert_response :unprocessable_entity
    assert_equal "https://g.page/r/exemplo/review", @outlet.reload.google_place_url
  end
end
