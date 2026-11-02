class Admin::QrCodesController < Admin::BaseController
  before_action :set_outlet
  before_action :set_plate

  def show
  end

  def download
    send_data @plate.png,
              type: "image/png",
              disposition: "attachment",
              filename: "placa-qr-#{@outlet.slug}.png"
  end

  private

  def set_outlet
    @outlet = current_tenant.outlets.find(params[:outlet_id])
  end

  def set_plate
    @public_url = public_review_url(@outlet.slug)
    @plate = QrCodePlate.new(outlet: @outlet, public_url: @public_url)
  end
end
