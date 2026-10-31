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

  test "exibe qr da propria unidade" do
    get admin_outlet_qr_code_path(@outlet)
    assert_response :success
    assert_includes response.body, @outlet.name
    assert_includes response.body, public_review_url(@outlet.slug)
  end

  test "nao permite acessar qr de outra unidade" do
    outro_tenant = Tenant.create!(name: "Outro", email: "outro@aprova.test", password: "senha123")
    outra_unidade = outro_tenant.outlets.create!(name: "Outra unidade", slug: "outra-unidade", google_place_url: "https://g.page/r/outra/review")

    get admin_outlet_qr_code_path(outra_unidade)
    assert_response :not_found
  end

  test "faz download do qr em png" do
    get download_admin_outlet_qr_code_path(@outlet)
    assert_response :success
    assert_equal "image/png", @response.media_type
    assert_includes @response.headers["Content-Disposition"], "attachment"
    assert_includes @response.headers["Content-Disposition"], "qr-#{@outlet.slug}.png"
    assert @response.body.bytesize.positive?
  end
end
