class Admin::SessionsController < ApplicationController
  def new
    redirect_to admin_root_path if current_tenant
  end

  def create
    tenant = Tenant.find_by(email: params[:email].to_s.strip.downcase)

    if tenant&.authenticate(params[:password].to_s) && tenant.status != "suspended"
      reset_session
      session[:tenant_id] = tenant.id
      redirect_to admin_root_path, notice: "Login realizado com sucesso."
    else
      flash.now[:alert] = "E-mail ou senha inválidos."
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    reset_session
    redirect_to login_path, notice: "Você saiu da sua conta."
  end
end
