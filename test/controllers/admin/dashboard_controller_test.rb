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
    assert_includes response.body, "4-5 estrelas redirecionadas"
    assert_includes response.body, "1-3 estrelas retidas"
    assert_includes response.body, "Escaneamentos do QR Code desde o início."
    assert_includes response.body, "Clientes que escolheram avaliar no Google."
    assert_includes response.body, "Relatos privados que ficaram com você."
    assert_equal "2", css_select("[data-testid='metric-visits']").first.text.strip
    assert_equal "2", css_select("[data-testid='metric-promoters']").first.text.strip
    assert_equal "1", css_select("[data-testid='metric-detractors']").first.text.strip
  end

  test "não expõe nomes técnicos de enum ou de tabela no dashboard" do
    get admin_root_path

    assert_response :success
    assert_not_includes response.body, "redirected_google"
    assert_not_includes response.body, "internal_feedback"
    assert_not_includes response.body, "accesses"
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

  test "gráfico agrupa acessos pelo dia local (America/Sao_Paulo)" do
    hoje = Time.zone.today
    # 23:30 de ontem em Brasília = 02:30 UTC de hoje.
    @outlet.accesses.create!(ip_address: "10.7.7.7", created_at: Time.zone.yesterday.end_of_day - 30.minutes)

    serie = Admin::DashboardController.accesses_by_day([ @outlet.id ], start_date: Time.zone.yesterday, end_date: hoje)

    assert_equal 1, serie[0].last
    assert_equal 0, serie[1].last
  end

  test "exibe o card de notas 5 estrelas de hoje" do
    2.times { |index| @outlet.reviews.create!(rating: 5, action_taken: "redirected_google", ip_address: "10.4.0.#{index + 1}") }
    @outlet.reviews.create!(rating: 4, action_taken: "redirected_google", ip_address: "10.4.0.9")
    @outlet.reviews.create!(rating: 5, action_taken: "redirected_google", ip_address: "10.4.0.8", created_at: Time.zone.yesterday.beginning_of_day + 10.hours)

    get admin_root_path

    assert_response :success
    card = css_select("[data-testid='five-star-card']").first.text.gsub(/\s+/, " ")
    assert_includes card, "Notas 5★ hoje"
    assert_includes card, "Notas 5★ hoje 2"
    assert_includes card, "↑ 1 vs. ontem"
  end

  test "card de notas 5 estrelas compara com ontem" do
    3.times { |index| @outlet.reviews.create!(rating: 5, action_taken: "redirected_google", ip_address: "10.5.0.#{index + 1}") }
    @outlet.reviews.create!(rating: 5, action_taken: "redirected_google", ip_address: "10.5.0.9", created_at: Time.zone.yesterday.beginning_of_day + 10.hours)

    get admin_root_path

    card = css_select("[data-testid='five-star-card']").first.text.gsub(/\s+/, " ")
    assert_includes card, "Notas 5★ hoje 3"
    assert_includes card, "↑ 2 vs. ontem"
  end

  test "card de notas 5 estrelas aparece antes do gráfico no HTML" do
    get admin_root_path

    card_position = response.body.index('data-testid="five-star-card"')
    chart_position = response.body.index('data-testid="access-chart"')

    assert card_position, "card de 5 estrelas não encontrado"
    assert chart_position, "gráfico de acessos não encontrado"
    assert_operator card_position, :<, chart_position
    assert_no_match(/order-(first|last|none)/, response.body)
  end

  test "card de notas 5 estrelas não segue o filtro de período do gráfico" do
    @outlet.reviews.create!(rating: 5, action_taken: "redirected_google", ip_address: "10.6.0.1")
    2.times { |index| @outlet.reviews.create!(rating: 5, action_taken: "redirected_google", ip_address: "10.6.0.#{index + 5}", created_at: 10.days.ago) }

    get admin_root_path(range: "24h")
    com_24h = css_select("[data-testid='five-star-card']").first.text.gsub(/\s+/, " ")

    get admin_root_path(range: "90d")
    com_90d = css_select("[data-testid='five-star-card']").first.text.gsub(/\s+/, " ")

    assert_equal com_24h, com_90d
    assert_includes com_90d, "Notas 5★ hoje 1"
  end
end

class Admin::DashboardFiveStarCountTest < ActiveSupport::TestCase
  setup do
    @tenant, @outlet = create_tenant_with_outlet
  end

  test "conta apenas avaliações 5★ da data informada" do
    @outlet.reviews.create!(rating: 5, action_taken: "redirected_google", created_at: Time.zone.today.beginning_of_day + 9.hours)
    @outlet.reviews.create!(rating: 4, action_taken: "redirected_google", created_at: Time.zone.today.beginning_of_day + 10.hours)
    @outlet.reviews.create!(rating: 5, action_taken: "redirected_google", created_at: Time.zone.yesterday.beginning_of_day + 10.hours)

    assert_equal 1, Admin::DashboardController.five_star_count([ @outlet.id ], Time.zone.today)
    assert_equal 1, Admin::DashboardController.five_star_count([ @outlet.id ], Time.zone.yesterday)
  end

  test "usa o fuso de Brasília na virada do dia" do
    # 23:30 de ontem em Brasília = 02:30 UTC de hoje.
    review = @outlet.reviews.create!(
      rating: 5,
      action_taken: "redirected_google",
      created_at: Time.zone.yesterday.end_of_day - 30.minutes
    )

    assert_equal Time.zone.yesterday.to_date, review.created_at.in_time_zone.to_date
    assert_equal 1, Admin::DashboardController.five_star_count([ @outlet.id ], Time.zone.yesterday)
    assert_equal 0, Admin::DashboardController.five_star_count([ @outlet.id ], Time.zone.today)
  end

  test "isola avaliações 5★ de outro tenant" do
    outra_unidade = create_tenant_with_outlet(
      { email: "cinco-estrelas@aprova.test", name: "Outra" },
      { slug: "outra-cinco-estrelas" }
    ).last
    outra_unidade.reviews.create!(rating: 5, action_taken: "redirected_google")

    assert_equal 0, Admin::DashboardController.five_star_count([ @outlet.id ], Time.zone.today)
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
