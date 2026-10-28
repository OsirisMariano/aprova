class HealthController < ApplicationController
  allow_browser versions: :all

  def show
    ActiveRecord::Base.connection.execute("SELECT 1")
    @db_status = "connected"
    @adapter = ActiveRecord::Base.connection.adapter_name
    status_code = :ok
  rescue StandardError
    @db_status = "disconnected"
    @adapter = "SQLite"
    status_code = :service_unavailable
  ensure
    respond_to do |format|
      format.json do
        payload = { status: status_code == :ok ? "ok" : "error", database: @db_status, adapter: @adapter }
        render json: JSON.generate(payload), status: status_code
      end
      format.html { render :show, status: status_code }
      format.any { head status_code }
    end
  end
end
