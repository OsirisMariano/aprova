class Admin::DashboardController < Admin::BaseController
  CHART_WINDOW_DAYS = 30

  DEFAULT_RANGE = "30d"

  CHART_RANGES = {
    "24h" => { label: "24 horas", granularity: :hour, buckets: 24 },
    "7d" => { label: "7 dias", granularity: :day, buckets: 7 },
    "30d" => { label: "30 dias", granularity: :day, buckets: 30 },
    "90d" => { label: "90 dias", granularity: :day, buckets: 90 }
  }.freeze

  def show
    @outlet_ids = current_tenant.outlets.pluck(:id)

    @accesses_count = Access.where(outlet_id: @outlet_ids).count
    @promoters_count = Review.where(outlet_id: @outlet_ids, action_taken: "redirected_google").count
    @detractors_count = Review.where(outlet_id: @outlet_ids, action_taken: "internal_feedback").count

    # Card "Notas 5★ hoje": sempre o dia corrente (não segue o filtro do gráfico).
    today_count = self.class.five_star_count(@outlet_ids, Time.zone.today)
    yesterday_count = self.class.five_star_count(@outlet_ids, Time.zone.yesterday)

    @five_star_today_count = today_count
    @five_star_delta = today_count - yesterday_count

    @range = CHART_RANGES.key?(params[:range].to_s) ? params[:range].to_s : DEFAULT_RANGE
    @accesses_series = self.class.accesses_series(@outlet_ids, @range)
  end

  # Quantidade de avaliações 5★ recebidas na data informada (fuso da aplicação).
  def self.five_star_count(outlet_ids, date)
    Review
      .where(outlet_id: outlet_ids, rating: 5, action_taken: "redirected_google")
      .where(created_at: date.all_day)
      .count
  end

  # Série de acessos para o gráfico, no formato
  # [{ label: "17/10", value: 12, tooltip: "12 acessos — 17/10" }, ...]
  #
  # `range` é uma das chaves de CHART_RANGES; valores inválidos caem no padrão.
  def self.accesses_series(outlet_ids, range = DEFAULT_RANGE)
    config = CHART_RANGES[range.to_s] || CHART_RANGES[DEFAULT_RANGE]

    case config[:granularity]
    when :hour
      hourly_accesses(outlet_ids, config[:buckets])
    else
      daily_accesses(outlet_ids, config[:buckets])
    end
  end

  # Retorna [[data, total_de_acessos], ...] cobrindo os últimos 30 dias,
  # incluindo dias sem acesso (zerados) para o gráfico não ter buracos.
  #
  # Importante: o SQLite guarda `created_at` em UTC. Agrupamos em Ruby com
  # `in_time_zone` para que o dia considerado seja o dia local (America/Sao_Paulo).
  def self.accesses_by_day(outlet_ids, start_date: (CHART_WINDOW_DAYS - 1).days.ago.to_date, end_date: Time.current.to_date)
    raw = daily_totals(outlet_ids, start_date, end_date)

    (start_date..end_date).map do |date|
      [ date, raw[date] || 0 ]
    end
  end

  class << self
    private

    # Agrupa acessos por data no fuso da aplicação.
    # O SQLite guarda `created_at` em UTC; deslocamos a data pelo offset local
    # para que a chave seja o dia em America/Sao_Paulo sem carregar as linhas.
    def daily_totals(outlet_ids, start_date, end_date)
      offset = Time.zone.utc_offset

      Access
        .where(outlet_id: outlet_ids)
        .where(created_at: start_date.beginning_of_day..end_date.end_of_day)
        .group(Arel.sql("date(created_at, '#{offset} seconds')"))
        .count
        .transform_keys { |key| Date.iso8601(key) }
    end

    def daily_accesses(outlet_ids, buckets)
      end_date = Time.current.to_date
      start_date = end_date - (buckets - 1)

      raw = daily_totals(outlet_ids, start_date, end_date)

      (start_date..end_date).map do |date|
        label = date.strftime("%d/%m")
        value = raw[date] || 0
        { label: label, value: value, tooltip: tooltip_for(value, label) }
      end
    end

    def hourly_accesses(outlet_ids, buckets)
      end_time = Time.current.beginning_of_hour
      start_time = end_time - (buckets - 1).hours

      raw = Access
            .where(outlet_id: outlet_ids)
            .where(created_at: start_time..end_time.end_of_hour)
            .group("strftime('%Y-%m-%d %H', created_at)")
            .count

      buckets.times.map do |index|
        time = start_time + index.hours
        # A chave precisa ser UTC porque o SQLite guarda `created_at` em UTC.
        value = raw[time.getutc.strftime("%Y-%m-%d %H")] || 0
        label = time.strftime("%Hh")
        when_label = "#{time.strftime('%d/%m')} às #{label}"
        { label: label, value: value, tooltip: tooltip_for(value, when_label) }
      end
    end

    def tooltip_for(value, when_label)
      "#{value} #{value == 1 ? 'acesso' : 'acessos'} — #{when_label}"
    end
  end
end
