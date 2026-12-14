class Admin::FeedbacksController < Admin::BaseController
  PER_PAGE = 10

  before_action :set_feedback, only: %i[show update]

  def index
    @status = valid_status
    outlet_ids = current_tenant.outlets.select(:id)

    base_scope = Review
                 .includes(:ai_suggestion, :outlet)
                 .where(outlet_id: outlet_ids)
                 .where(action_taken: :internal_feedback)

    @pending_count = base_scope.where(status: :pending).count
    @replied_count = base_scope.where(status: :replied).count
    @archived_count = base_scope.where(status: :archived).count

    @total_count = { "pending" => @pending_count, "replied" => @replied_count, "archived" => @archived_count }.fetch(@status)
    @total_pages = [ (@total_count.to_f / PER_PAGE).ceil, 1 ].max
    @page = normalized_page(params[:page], @total_pages)

    @feedbacks = base_scope
                 .where(status: @status)
                 .order(created_at: :desc, id: :desc)
                 .offset((@page - 1) * PER_PAGE)
                 .limit(PER_PAGE)

    @from = @total_count.zero? ? 0 : ((@page - 1) * PER_PAGE) + 1
    @to = [ @page * PER_PAGE, @total_count ].min
  end

  def show
  end

  def update
    new_status = params[:status].to_s

    unless %w[replied archived].include?(new_status)
      redirect_back fallback_location: admin_feedbacks_path, alert: "Status inválido."
      return
    end

    unless @feedback.pending?
      redirect_back fallback_location: admin_feedbacks_path, alert: "Não é possível alterar este feedback."
      return
    end

    if @feedback.update(status: new_status)
      redirect_to admin_feedbacks_path(status: return_status, page: params[:page].presence),
                  notice: "Feedback atualizado com sucesso."
    else
      redirect_back fallback_location: admin_feedbacks_path, alert: "Não foi possível atualizar o feedback."
    end
  end

  private

  def valid_status
    status = params[:status].to_s
    %w[pending replied archived].include?(status) ? status : "pending"
  end

  def return_status
    status = params[:return_status].to_s
    %w[pending replied archived].include?(status) ? status : "pending"
  end

  def normalized_page(raw_page, total_pages)
    page = Integer(raw_page.to_s, exception: false)
    return 1 if page.nil? || page < 1

    [ page, total_pages ].min
  end

  def set_feedback
    @feedback = Review
                .includes(:ai_suggestion, :outlet)
                .where(outlet_id: current_tenant.outlets.select(:id))
                .find(params[:id])
  end
end
