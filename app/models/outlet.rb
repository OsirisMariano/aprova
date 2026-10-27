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

  before_validation :normalize_slug

  private

  def normalize_slug
    self.slug = slug.to_s.strip.downcase
  end
end
