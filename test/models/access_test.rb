require "test_helper"

class AccessTest < ActiveSupport::TestCase
  setup do
    @tenant, @outlet = create_tenant_with_outlet
  end

  test "acesso válido é persistido e vinculado à unidade" do
    access = @outlet.accesses.create!(ip_address: "189.10.20.30", user_agent: "Mozilla/5.0")

    assert access.persisted?
    assert_equal @outlet, access.outlet
  end

  test "acesso pode ser registrado sem ip e sem user_agent" do
    assert @outlet.accesses.create.valid?
  end

  test "ip_address aceita no máximo 45 caracteres (IPv6)" do
    access = @outlet.accesses.build(ip_address: "a" * 46)
    assert_not access.valid?
  end

  test "acesso exige unidade" do
    assert_not Access.new(ip_address: "127.0.0.1").valid?
  end
end
