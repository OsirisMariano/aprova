class Admin::FeedbacksController < Admin::BaseController
  before_action :set_feedback, only: :show

  def index
    @feedbacks = Review
                 .includes(:ai_suggestion, :outlet)
                 .where(outlet_id: outlet_ids)
                 .where(action_taken: :internal_feedback, status: :pending)
                 .order(created_at: :desc)
  end

  def show
  end

  private

  def outlet_ids
    @outlet_ids ||= current_tenant.outlets.select(:id)
  end

  def set_feedback
    @feedback = Review
                .includes(:ai_suggestion, :outlet)
                .where(outlet_id: outlet_ids)
                .find(params[:id])
  end
end
