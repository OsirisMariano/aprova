require "test_helper"

class Admin::QrCodesControllerTest < ActionDispatch::IntegrationTest
  setup do
    @tenant, @outlet = create_tenant_with_outlet
    post login_path, params: { email: @tenant.email, password: "senha123" }
  end

  test "pagina de qr exige login" do
    delete logout_path
    get admin_outlet_qr_code_path(@outlet)
    assert_redirected_to login_path
  end

  test "download de qr exige login" do
    delete logout_path
    get download_admin_outlet_qr_code_path(@outlet)
    assert_redirected_to login_path
  end

  test "exibe placa da propria unidade" do
    get admin_outlet_qr_code_path(@outlet)
    assert_response :success
    assert_includes response.body, @outlet.name
    assert_includes response.body, public_review_url(@outlet.slug)
    assert_includes response.body, "Placa pronta para impressão"
    assert_select "img[alt=?]", "Placa com QR Code para avaliação"
  end

  test "nao permite acessar qr de outra unidade" do
    outra_unidade = create_outlet_from_other_tenant

    get admin_outlet_qr_code_path(outra_unidade)
    assert_response :not_found
  end

  test "nao permite baixar qr de outra unidade" do
    outra_unidade = create_outlet_from_other_tenant

    get download_admin_outlet_qr_code_path(outra_unidade)
    assert_response :not_found
  end

  test "faz download da placa em png de alta resolucao" do
    get download_admin_outlet_qr_code_path(@outlet)
    assert_response :success
    assert_equal "image/png", @response.media_type
    assert_includes @response.headers["Content-Disposition"], "attachment"
    assert_includes @response.headers["Content-Disposition"], "placa-qr-#{@outlet.slug}.png"
    assert_equal "\x89PNG\r\n\x1A\n".b, @response.body.byteslice(0, 8)

    image = ChunkyPNG::Image.from_blob(@response.body)
    assert_equal QrCodePlate::WIDTH, image.width
    assert_equal QrCodePlate::HEIGHT, image.height
  end

  private

  def create_outlet_from_other_tenant
    outro_tenant = Tenant.create!(name: "Outro", email: "outro@aprova.test", password: "senha123")
    outro_tenant.outlets.create!(name: "Outra unidade", slug: "outra-unidade", google_place_url: "https://g.page/r/outra/review")
  end
end
