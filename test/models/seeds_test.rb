require "test_helper"

class SeedsTest < ActiveSupport::TestCase
  test "db:seed popula dados de demonstração de forma idempotente" do
    Rails.application.load_seed

    tenant = Tenant.find_by(email: "demo@aprova.app")
    assert_not_nil tenant
    assert tenant.authenticate("password123")
    assert_not_nil tenant.settings
    assert tenant.settings.telegram_chat_id.present?

    outlet = Outlet.find_by(slug: "pizzaria-bella-napoli")
    assert_not_nil outlet
    assert_equal tenant, outlet.tenant
    assert_equal 12, outlet.accesses.count
    assert_equal 8, outlet.reviews.count
    assert_equal 5, outlet.reviews.redirected_google.count
    assert_equal 3, outlet.reviews.internal_feedback.count
    assert_equal 3, AiSuggestion.count

    # Segunda execução não deve duplicar registros
    assert_no_difference [ "Tenant.count", "Outlet.count", "Access.count", "Review.count", "AiSuggestion.count" ] do
      Rails.application.load_seed
    end
  end
end
