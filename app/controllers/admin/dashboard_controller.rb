class Admin::DashboardController < Admin::BaseController
  def show
    @outlet_ids = current_tenant.outlets.pluck(:id)

    @accesses_count = Access.where(outlet_id: @outlet_ids).count
    @promoters_count = Review.where(outlet_id: @outlet_ids, action_taken: "redirected_google").count
    @detractors_count = Review.where(outlet_id: @outlet_ids, action_taken: "internal_feedback").count

    @accesses_by_day = last_30_days_accesses
  end

  private

  def last_30_days_accesses
    start_date = 29.days.ago.to_date
    end_date = Time.current.to_date

    raw = Access
          .where(outlet_id: @outlet_ids)
          .where(created_at: start_date.beginning_of_day..end_date.end_of_day)
          .group("date(created_at)")
          .count

    (start_date..end_date).map do |date|
      [ date, raw[date] || 0 ]
    end
  end
end
