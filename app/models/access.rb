class Access < ApplicationRecord
  belongs_to :outlet

  validates :ip_address, length: { maximum: 45 }, allow_blank: true
  validates :user_agent, length: { maximum: 255 }, allow_blank: true
end
