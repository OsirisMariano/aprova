class Admin::SettingsController < Admin::BaseController
  def show
    @settings = current_tenant.settings || current_tenant.build_settings
    @outlets = current_tenant.outlets.order(:name)
  end

  def update
    @settings = current_tenant.settings || current_tenant.build_settings

    if @settings.update(settings_params)
      redirect_to admin_settings_path, notice: "Configurações salvas com sucesso."
    else
      @outlets = current_tenant.outlets.order(:name)
      render :show, status: :unprocessable_entity
    end
  end

  private

  def settings_params
    params.require(:tenant_setting).permit(:telegram_chat_id)
  end
end
