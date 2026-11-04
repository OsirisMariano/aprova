class Admin::BaseController < ApplicationController
  layout "admin"

  before_action :authenticate_tenant!
  before_action :set_pending_feedbacks_count

  private

  def authenticate_tenant!
    redirect_to login_path unless current_tenant
  end

  def set_pending_feedbacks_count
    return unless current_tenant

    outlet_ids = current_tenant.outlets.select(:id)
    @pending_feedbacks_count = Review.where(outlet_id: outlet_ids, action_taken: :internal_feedback, status: :pending).count
  end
end
