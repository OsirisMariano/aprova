class Tenant < ApplicationRecord
  has_secure_password

  has_one :settings, class_name: "TenantSetting", dependent: :destroy
  has_many :outlets, dependent: :destroy

  STATUSES = %w[active suspended trial].freeze

  validates :name, presence: true, length: { maximum: 150 }
  validates :email, presence: true, length: { maximum: 255 },
                    uniqueness: { case_sensitive: false },
                    format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :status, inclusion: { in: STATUSES }

  before_validation :normalize_email

  private

  def normalize_email
    self.email = email.to_s.strip.downcase
  end
end
