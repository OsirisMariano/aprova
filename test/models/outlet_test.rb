require "test_helper"

class OutletTest < ActiveSupport::TestCase
  setup do
    @tenant, @outlet = create_tenant_with_outlet
  end

  test "unidade válida é persistida" do
    assert @outlet.persisted?
    assert @outlet.valid?
  end

  test "pertence a um tenant" do
    assert_equal @tenant, @outlet.tenant
  end

  test "slug é obrigatório e único" do
    sem_slug = @tenant.outlets.build(name: "Sem slug", slug: "", google_place_url: "https://g.page/x")
    assert_not sem_slug.valid?

    duplicado = @tenant.outlets.build(name: "Outra", slug: "demo-centro", google_place_url: "https://g.page/y")
    assert_not duplicado.valid?
    assert_includes duplicado.errors[:slug], "has already been taken"
  end

  test "slug normaliza maiúsculas e espaços nas bordas" do
    outlet = @tenant.outlets.build(name: "Unidade Sul", slug: "  Unidade-Sul  ", google_place_url: "https://g.page/sul")
    outlet.valid?
    assert_equal "unidade-sul", outlet.slug
  end

  test "slug rejeita caracteres inválidos" do
    outlet = @tenant.outlets.build(name: "Inválido", slug: "unidade sul!", google_place_url: "https://g.page/x")
    assert_not outlet.valid?
    assert_includes outlet.errors[:slug].first, "letras minúsculas"
  end

  test "google_place_url é obrigatória" do
    outlet = @tenant.outlets.build(name: "Sem link", slug: "sem-link", google_place_url: "")
    assert_not outlet.valid?
    assert_includes outlet.errors[:google_place_url], "can't be blank"
  end

  test "possui muitas avaliações e acessos" do
    @outlet.reviews.create!(rating: 5, action_taken: "redirected_google")
    @outlet.accesses.create!(ip_address: "127.0.0.1")

    assert_equal 1, @outlet.reviews.count
    assert_equal 1, @outlet.accesses.count
  end

  test "destruir a unidade remove avaliações e acessos" do
    @outlet.reviews.create!(rating: 2, action_taken: "internal_feedback", comment: "Comida fria demais")
    @outlet.accesses.create!(ip_address: "127.0.0.1")

    assert_difference -> { Review.count }, -1 do
      assert_difference -> { Access.count }, -1 do
        @outlet.destroy
      end
    end
  end
end
