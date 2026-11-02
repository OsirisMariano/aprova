class ApplicationController < ActionController::Base
  helper_method :current_tenant

  private

  def current_tenant
    return @current_tenant if defined?(@current_tenant)

    @current_tenant = Tenant.find_by(id: session[:tenant_id])
  end

  def authenticate_tenant!
    return if current_tenant

    redirect_to login_path, alert: "Entre para acessar a área administrativa."
  end
end
