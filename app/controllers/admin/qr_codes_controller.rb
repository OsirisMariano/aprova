require "rqrcode"
require "chunky_png"

class Admin::QrCodesController < Admin::BaseController
  before_action :set_outlet

  def show
    @public_url = public_review_url(@outlet.slug)
    @qr = RQRCode::QRCode.new(@public_url)
  end

  def download
    @public_url = public_review_url(@outlet.slug)
    qr = RQRCode::QRCode.new(@public_url)
    png = qr.as_png(size: 1024, border_modules: 4, module_px_size: 6)
    send_data png.to_s, type: "image/png", disposition: "attachment", filename: "qr-#{@outlet.slug}.png"
  end

  private

  def set_outlet
    @outlet = current_tenant.outlets.find(params[:outlet_id])
  end
end
