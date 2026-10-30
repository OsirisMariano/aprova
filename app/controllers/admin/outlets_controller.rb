class Admin::OutletsController < Admin::BaseController
  before_action :set_outlet

  def edit
  end

  def update
    if @outlet.update(outlet_params)
      redirect_to admin_settings_path, notice: "Unidade atualizada com sucesso."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private

  def set_outlet
    @outlet = current_tenant.outlets.find(params[:id])
  end

  def outlet_params
    params.require(:outlet).permit(:name, :google_place_url)
  end
end
