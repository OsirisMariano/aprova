require "test_helper"

class Admin::SessionsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @tenant, @outlet = create_tenant_with_outlet
  end

  test "página de login está disponível para visitante" do
    get login_path
    assert_response :success
    assert_select "form[action=?]", login_path
    assert_select "input[name=email]"
    assert_select "input[name=password]"
  end

  test "login com credenciais válidas cria sessão e redireciona ao painel" do
    post login_path, params: { email: "  DEMO@APROVA.TEST ", password: "senha123" }

    assert_redirected_to admin_root_path
    follow_redirect!
    assert_response :success
    assert_includes response.body, @tenant.name
  end

  test "login com senha inválida não cria sessão" do
    post login_path, params: { email: @tenant.email, password: "incorreta" }

    assert_response :unprocessable_entity
    assert_includes response.body, "E-mail ou senha inválidos"

    get admin_root_path
    assert_redirected_to login_path
  end

  test "tenant suspenso não consegue entrar" do
    @tenant.update!(status: "suspended")

    post login_path, params: { email: @tenant.email, password: "senha123" }
    assert_response :unprocessable_entity

    get admin_root_path
    assert_redirected_to login_path
  end

  test "logout encerra sessão e bloqueia área administrativa" do
    post login_path, params: { email: @tenant.email, password: "senha123" }
    assert_redirected_to admin_root_path

    delete logout_path
    assert_redirected_to login_path

    get admin_root_path
    assert_redirected_to login_path
  end

  test "sessão autenticada pertence ao tenant logado" do
    post login_path, params: { email: @tenant.email, password: "senha123" }
    follow_redirect!

    assert_includes response.body, @tenant.name
    assert_not_includes response.body, @outlet.slug
  end
end
