class TenantSetting < ApplicationRecord
  belongs_to :tenant

  validates :tenant_id, uniqueness: true
  validates :telegram_chat_id, length: { maximum: 50 }, allow_blank: true
  validates :telegram_verification_code, length: { maximum: 10 }, allow_blank: true
end
