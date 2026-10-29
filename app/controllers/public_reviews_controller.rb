class PublicReviewsController < ApplicationController
  RATE_LIMIT_MESSAGE = "Você já enviou uma avaliação recentemente para este local. Tente novamente em 15 minutos."

  before_action :set_outlet
  before_action :enforce_rate_limit, only: %i[rate feedback]

  def show
    record_access
  end

  def rate
    @rating = params[:rating].to_i

    unless (1..5).cover?(@rating)
      redirect_to public_review_path(@outlet.slug), alert: "Selecione uma nota de 1 a 5 estrelas."
      return
    end

    if @rating >= 4
      @outlet.reviews.create!(
        rating: @rating,
        action_taken: "redirected_google",
        status: "replied",
        ip_address: client_ip
      )
      redirect_to @outlet.google_place_url, allow_other_host: true, status: :see_other
    else
      @review = @outlet.reviews.build(rating: @rating, action_taken: "internal_feedback")
      render :feedback, status: :ok
    end
  end

  def feedback
    @review = @outlet.reviews.build(feedback_params)
    @review.action_taken = "internal_feedback"
    @review.status = "pending"
    @review.ip_address = client_ip
    @rating = (1..3).cover?(@review.rating) ? @review.rating : 3

    if @review.save
      ReviewFeedbackJob.perform_later(@review.id)
      redirect_to thank_you_public_review_path(@outlet.slug), status: :see_other
    else
      render :feedback, status: :unprocessable_entity
    end
  end

  def thank_you
  end

  private

  def set_outlet
    @outlet = Outlet.includes(:tenant).find_by!(slug: params[:slug].to_s.strip.downcase)
  end

  def enforce_rate_limit
    return unless Review.rate_limited?(outlet_id: @outlet.id, ip_address: client_ip)

    redirect_to public_review_path(@outlet.slug), alert: RATE_LIMIT_MESSAGE, status: :see_other
  end

  def feedback_params
    params.require(:review).permit(:rating, :comment, :customer_name, :customer_contact)
  end

  def client_ip
    request.remote_ip.to_s.first(45)
  end

  def record_access
    @outlet.accesses.create!(
      ip_address: client_ip,
      user_agent: request.user_agent.to_s.first(255).presence
    )
  rescue StandardError => e
    Rails.logger.warn("Falha ao registrar acesso para outlet=#{@outlet.id}: #{e.message}")
  end
end
