class Outlet < ApplicationRecord
  belongs_to :tenant
  has_many :reviews, dependent: :destroy
  has_many :accesses, dependent: :destroy

  validates :name, presence: true, length: { maximum: 150 }
  validates :slug, presence: true, uniqueness: true,
                   length: { maximum: 100 },
                   format: { with: /\A[a-z0-9]+(?:-[a-z0-9]+)*\z/,
                             message: "deve conter apenas letras minúsculas, números e hífens" }
  validates :google_place_url, presence: true
  validate :google_place_url_is_http

  before_validation :normalize_slug

  private

  def normalize_slug
    self.slug = slug.to_s.strip.downcase
  end

  def google_place_url_is_http
    return if google_place_url.blank?

    uri = URI.parse(google_place_url)
    return if uri.is_a?(URI::HTTP) && uri.host.present?

    errors.add(:google_place_url, "deve ser uma URL HTTP ou HTTPS válida")
  rescue URI::InvalidURIError
    errors.add(:google_place_url, "deve ser uma URL HTTP ou HTTPS válida")
  end
end
