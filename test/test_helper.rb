ENV["RAILS_ENV"] ||= "test"
require_relative "../config/environment"
require "rails/test_help"

module ActiveSupport
  class TestCase
    # Roda os testes em paralelo com o número de workers disponíveis.
    parallelize(workers: :number_of_processors)

    # Carrega todos os fixtures de test/fixtures/*.yml.
    fixtures :all

    # Método auxiliar para criar uma empresa completa (tenant + unidade).
    def create_tenant_with_outlet(tenant_attrs = {}, outlet_attrs = {})
      tenant = Tenant.create!({
        name: "Restaurante Demo",
        email: "demo@aprova.test",
        password: "senha123",
        password_confirmation: "senha123"
      }.merge(tenant_attrs))

      outlet = tenant.outlets.create!({
        name: "Unidade Centro",
        slug: "demo-centro",
        google_place_url: "https://g.page/r/exemplo/review"
      }.merge(outlet_attrs))

      [ tenant, outlet ]
    end
  end
end
