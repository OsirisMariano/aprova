require "test_helper"

class Admin::DashboardControllerTest < ActionDispatch::IntegrationTest
  setup do
    @tenant, @outlet = create_tenant_with_outlet
    post login_path, params: { email: @tenant.email, password: "senha123" }
  end

  test "dashboard exige login" do
    delete logout_path
    get admin_root_path
    assert_redirected_to login_path
  end

  test "exibe métricas apenas dos dados próprios do tenant" do
    @outlet.accesses.create!(ip_address: "10.0.0.1", user_agent: "Test/1.0")
    @outlet.accesses.create!(ip_address: "10.0.0.2", user_agent: "Test/1.0")
    @outlet.reviews.create!(rating: 5, action_taken: "redirected_google", ip_address: "10.0.0.1")
    @outlet.reviews.create!(rating: 4, action_taken: "redirected_google", ip_address: "10.0.0.2")
    @outlet.reviews.create!(rating: 2, action_taken: "internal_feedback", comment: "Demorou muito para atender", ip_address: "10.0.0.3")

    outro_tenant = Tenant.create!(name: "Outro", email: "outro@aprova.test", password: "senha123")
    outra_unidade = outro_tenant.outlets.create!(name: "Outra unidade", slug: "outra-unidade", google_place_url: "https://g.page/r/outra/review")
    outra_unidade.accesses.create!(ip_address: "192.168.1.1")
    outra_unidade.reviews.create!(rating: 5, action_taken: "redirected_google", ip_address: "192.168.1.1")
    outra_unidade.reviews.create!(rating: 1, action_taken: "internal_feedback", comment: "Muito insatisfeito com o serviço", ip_address: "192.168.1.2")

    get admin_root_path
    assert_response :success
    assert_includes response.body, @tenant.name
    assert_includes response.body, "Total de acessos"
    assert_includes response.body, "2"
    assert_includes response.body, "4-5 estrelas redirecionadas"
    assert_includes response.body, "1-3 estrelas retidas"
  end

  test "gráfico agrupa acessos por dia incluindo dias zerados" do
    hoje = Time.current.to_date
    @outlet.accesses.create!(ip_address: "10.1.1.1", created_at: hoje.beginning_of_day + 10.hours)
    @outlet.accesses.create!(ip_address: "10.1.1.2", created_at: hoje.beginning_of_day + 12.hours)
    @outlet.accesses.create!(ip_address: "10.1.1.3", created_at: 5.days.ago)

    serie = Admin::DashboardController.accesses_by_day([ @outlet.id ])

    assert_equal 30, serie.size
    assert_equal hoje, serie.last.first
    assert_equal 2, serie.last.last
    assert_equal 1, serie[-6].last
  end

  test "gráfico ignora acessos de outra unidade" do
    outra_unidade = create_tenant_with_outlet(
      { email: "outra@aprova.test", name: "Outra" },
      { slug: "outra-unidade" }
    ).last
    outra_unidade.accesses.create!(ip_address: "10.9.9.9")

    serie = Admin::DashboardController.accesses_by_day([ @outlet.id ])

    assert_equal 0, serie.sum(&:last)
  end
end

class Admin::DashboardChartSeriesTest < ActiveSupport::TestCase
  setup do
    @tenant, @outlet = create_tenant_with_outlet
  end

  test "série de 24h tem 24 buckets horários" do
    @outlet.accesses.create!(ip_address: "10.2.0.1", created_at: 2.hours.ago)

    serie = Admin::DashboardController.accesses_series([ @outlet.id ], "24h")

    assert_equal 24, serie.size
    assert_equal 1, serie[-3][:value]
    assert_includes serie[-3][:tooltip], "1 acesso —"
  end

  test "série diária respeita o período escolhido" do
    assert_equal 7, Admin::DashboardController.accesses_series([ @outlet.id ], "7d").size
    assert_equal 30, Admin::DashboardController.accesses_series([ @outlet.id ], "30d").size
    assert_equal 90, Admin::DashboardController.accesses_series([ @outlet.id ], "90d").size
  end

  test "range inválido cai no padrão de 30 dias" do
    assert_equal 30, Admin::DashboardController.accesses_series([ @outlet.id ], "12m").size
  end

  test "série inclui dias sem acesso zerados" do
    @outlet.accesses.create!(ip_address: "10.3.0.1", created_at: 5.days.ago)

    serie = Admin::DashboardController.accesses_series([ @outlet.id ], "7d")

    assert_equal 1, serie.sum { |point| point[:value] }
    assert_equal 6, serie.count { |point| point[:value].zero? }
  end

  test "série isola acessos de outra unidade" do
    outra_unidade = create_tenant_with_outlet(
      { email: "outra-serie@aprova.test", name: "Outra" },
      { slug: "outra-serie" }
    ).last
    outra_unidade.accesses.create!(ip_address: "10.9.9.8")

    serie = Admin::DashboardController.accesses_series([ @outlet.id ], "30d")

    assert_equal 0, serie.sum { |point| point[:value] }
  end
end
