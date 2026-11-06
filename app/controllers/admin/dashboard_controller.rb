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

    @range = CHART_RANGES.key?(params[:range].to_s) ? params[:range].to_s : DEFAULT_RANGE
    @accesses_series = self.class.accesses_series(@outlet_ids, @range)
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
  # Importante: no SQLite a expressão `date(created_at)` volta como String
  # ("2026-10-07"), por isso a busca no hash usa `iso8601` e não o objeto Date.
  def self.accesses_by_day(outlet_ids, start_date: (CHART_WINDOW_DAYS - 1).days.ago.to_date, end_date: Time.current.to_date)
    raw = Access
          .where(outlet_id: outlet_ids)
          .where(created_at: start_date.beginning_of_day..end_date.end_of_day)
          .group("date(created_at)")
          .count

    (start_date..end_date).map do |date|
      [ date, raw[date.iso8601] || 0 ]
    end
  end

  class << self
    private

    def daily_accesses(outlet_ids, buckets)
      end_date = Time.current.to_date
      start_date = end_date - (buckets - 1)

      raw = Access
            .where(outlet_id: outlet_ids)
            .where(created_at: start_date.beginning_of_day..end_date.end_of_day)
            .group("date(created_at)")
            .count

      (start_date..end_date).map do |date|
        label = date.strftime("%d/%m")
        value = raw[date.iso8601] || 0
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
