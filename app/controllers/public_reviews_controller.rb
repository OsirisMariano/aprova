class PublicReviewsController < ApplicationController
  before_action :set_outlet

  def show
    record_access
  end

  private

  def set_outlet
    @outlet = Outlet.includes(:tenant).find_by!(slug: params[:slug].to_s.strip.downcase)
  end

  def record_access
    @outlet.accesses.create!(
      ip_address: request.remote_ip.to_s.first(45),
      user_agent: request.user_agent.to_s.first(255).presence
    )
  rescue StandardError => e
    Rails.logger.warn("Falha ao registrar acesso para outlet=#{@outlet.id}: #{e.message}")
  end
end
