require "test_helper"

# Guarda de estrutura: o layout admin é o único dono do <main> e cada tela
# deve declarar exatamente um <h1> no corpo.
class Admin::LayoutTest < ActionDispatch::IntegrationTest
  setup do
    @tenant, @outlet = create_tenant_with_outlet
    post login_path, params: { email: @tenant.email, password: "senha123" }
  end

  def assert_estrutura_padrao
    assert_response :success
    assert_select "main", count: 1, message: "esperado um único landmark <main>"
    assert_select "h1", count: 1, message: "esperado exatamente um <h1>"
  end

  test "dashboard usa a estrutura padrão" do
    get admin_root_path
    assert_estrutura_padrao
  end

  test "caixa de entrada usa a estrutura padrão" do
    get admin_feedbacks_path
    assert_estrutura_padrao
  end

  test "configurações usa a estrutura padrão" do
    get admin_settings_path
    assert_estrutura_padrao
  end

  test "edição de unidade usa a estrutura padrão" do
    get edit_admin_outlet_path(@outlet)
    assert_estrutura_padrao
  end

  test "qr code usa a estrutura padrão" do
    get admin_outlet_qr_code_path(@outlet)
    assert_estrutura_padrao
  end

  test "configurações não duplica o container do layout" do
    get admin_settings_path

    assert_select "main main", count: 0
    assert_select "main.mx-auto", count: 0
  end
end
