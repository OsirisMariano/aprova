class Admin::DashboardController < Admin::BaseController
  CHART_WINDOW_DAYS = 30

  def show
    @outlet_ids = current_tenant.outlets.pluck(:id)

    @accesses_count = Access.where(outlet_id: @outlet_ids).count
    @promoters_count = Review.where(outlet_id: @outlet_ids, action_taken: "redirected_google").count
    @detractors_count = Review.where(outlet_id: @outlet_ids, action_taken: "internal_feedback").count

    @accesses_by_day = self.class.accesses_by_day(@outlet_ids)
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
end
