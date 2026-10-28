require "test_helper"

class TenantTest < ActiveSupport::TestCase
  def build_tenant(attrs = {})
    Tenant.new({
      name: "Restaurante Demo",
      email: "dono@aprova.test",
      password: "senha123",
      password_confirmation: "senha123"
    }.merge(attrs))
  end

  test "tenant válido é persistido" do
    assert build_tenant.save
  end

  test "nome é obrigatório" do
    tenant = build_tenant(name: "")
    assert_not tenant.valid?
    assert_includes tenant.errors[:name], "can't be blank"
  end

  test "e-mail é obrigatório e válido" do
    assert_not build_tenant(email: "").valid?
    assert_not build_tenant(email: "sem-arroba").valid?
  end

  test "e-mail é único ignorando maiúsculas/minúsculas" do
    build_tenant(email: "Dono@Aprova.test").save!
    duplicado = build_tenant(email: "dono@aprova.test")
    assert_not duplicado.valid?
    assert_includes duplicado.errors[:email], "has already been taken"
  end

  test "e-mail é normalizado para minúsculas e sem espaços" do
    tenant = build_tenant(email: "  DONO@Aprova.TEST  ")
    tenant.valid?
    assert_equal "dono@aprova.test", tenant.email
  end

  test "status aceita apenas active, suspended ou trial" do
    assert build_tenant(status: "trial").valid?
    assert_not build_tenant(status: "cancelado").valid?
  end

  test "status padrão é active" do
    assert_equal "active", Tenant.new.status
  end

  test "senha é obrigatória na criação" do
    tenant = Tenant.new(name: "Sem senha", email: "sem@aprova.test")
    assert_not tenant.valid?
    assert tenant.errors[:password].any?
  end

  test "possui muitas unidades e uma configuração" do
    tenant, outlet = create_tenant_with_outlet
    tenant.create_settings!(telegram_chat_id: "123456")

    assert_equal [ outlet ], tenant.outlets.to_a
    assert_equal "123456", tenant.settings.telegram_chat_id
  end

  test "não permite criar segunda configuração para o mesmo tenant" do
    tenant, = create_tenant_with_outlet
    TenantSetting.create!(tenant: tenant, telegram_chat_id: "123")
    duplicada = TenantSetting.new(tenant: tenant, telegram_chat_id: "456")

    assert_not duplicada.valid?
    assert_includes duplicada.errors[:tenant_id], "has already been taken"
  end

  test "destruir o tenant remove unidades e configurações" do
    tenant, outlet = create_tenant_with_outlet
    tenant.create_settings!

    assert_difference -> { Outlet.count }, -1 do
      assert_difference -> { TenantSetting.count }, -1 do
        tenant.destroy
      end
    end

    assert_not Outlet.exists?(outlet.id)
  end
end
