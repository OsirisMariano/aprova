class Admin::DashboardController < Admin::BaseController
  def show
    @outlet_ids = current_tenant.outlets.pluck(:id)

    @accesses_count = Access.where(outlet_id: @outlet_ids).count
    @promoters_count = Review.where(outlet_id: @outlet_ids, action_taken: "redirected_google").count
    @detractors_count = Review.where(outlet_id: @outlet_ids, action_taken: "internal_feedback").count
  end
end
