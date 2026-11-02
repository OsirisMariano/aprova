require "base64"
require "chunky_png"
require "erb"
require "rqrcode"

class QrCodePlate
  WIDTH = 1200
  HEIGHT = 1500
  QR_SIZE = 720
  MAX_NAME_LENGTH = 60
  VIPS_LOCK = Mutex.new

  def initialize(outlet:, public_url:)
    @outlet = outlet
    @public_url = public_url
  end

  def svg
    @svg ||= <<~SVG
      <?xml version="1.0" encoding="UTF-8"?>
      <svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink"
           width="#{WIDTH}" height="#{HEIGHT}" viewBox="0 0 #{WIDTH} #{HEIGHT}"
           class="h-auto w-full" role="img" aria-label="Placa com QR Code para avaliação">
        <rect width="#{WIDTH}" height="#{HEIGHT}" fill="#ffffff"/>
        <rect x="30" y="30" width="1140" height="1440" rx="36" fill="none" stroke="#0f172a" stroke-width="3"/>
        <text x="600" y="90" text-anchor="middle" font-family="DejaVu Sans, sans-serif" font-size="24" font-weight="700" letter-spacing="6" fill="#4f46e5">APROVA</text>
        #{name_text(@outlet.tenant.name, y: 165, font_size: 52, font_weight: 700)}
        #{name_text(@outlet.name, y: 230, font_size: 36, color: "#475569")}
        <image x="240" y="310" width="#{QR_SIZE}" height="#{QR_SIZE}" xlink:href="#{qr_data_uri}"/>
        <text x="600" y="1160" text-anchor="middle" font-family="DejaVu Sans, sans-serif" font-size="46" font-weight="700" fill="#0f172a">Como foi sua experiência hoje?</text>
        <text x="600" y="1240" text-anchor="middle" font-family="DejaVu Sans, sans-serif" font-size="30" fill="#334155">Aponte a câmera do celular para o QR Code</text>
        <text x="600" y="1300" text-anchor="middle" font-family="DejaVu Sans, sans-serif" font-size="26" fill="#64748b">Avalie em poucos segundos, sem instalar aplicativo</text>
        <line x1="100" y1="1360" x2="1100" y2="1360" stroke="#e2e8f0" stroke-width="2"/>
        <text x="600" y="1420" text-anchor="middle" font-family="DejaVu Sans, sans-serif" font-size="24" fill="#64748b">Sua opinião ajuda a melhorar nosso atendimento</text>
      </svg>
    SVG
  end

  def svg_data_uri
    "data:image/svg+xml;base64,#{Base64.strict_encode64(svg)}"
  end

  def png
    require "vips"

    VIPS_LOCK.synchronize do
      # O SVG é montado internamente e todos os dados do tenant são escapados.
      Vips.block_untrusted(false)
      Vips::Image.svgload_buffer(svg).write_to_buffer(".png")
    ensure
      Vips.block_untrusted(true)
    end
  end

  private

  def qr_data_uri
    qr = RQRCode::QRCode.new(@public_url)
    png = qr.as_png(size: QR_SIZE, border_modules: 4)
    "data:image/png;base64,#{Base64.strict_encode64(png.to_s)}"
  end

  def name_text(value, y:, font_size:, font_weight: 400, color: "#0f172a")
    name = value.to_s.gsub(/\s+/, " ").strip
    name = "#{name.first(MAX_NAME_LENGTH - 1).rstrip}…" if name.length > MAX_NAME_LENGTH
    fit = name.length > 38 ? ' textLength="1000" lengthAdjust="spacingAndGlyphs"' : ""

    %(<text x="600" y="#{y}" text-anchor="middle" font-family="DejaVu Sans, sans-serif" font-size="#{font_size}" font-weight="#{font_weight}" fill="#{color}"#{fit}>#{ERB::Util.html_escape(name)}</text>)
  end
end
