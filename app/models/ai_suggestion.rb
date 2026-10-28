class AiSuggestion < ApplicationRecord
  belongs_to :review

  validates :review_id, uniqueness: true
  validates :suggested_text, presence: true
  validates :sentiment_detected, length: { maximum: 30 }, allow_blank: true
  validates :model_used, presence: true, length: { maximum: 50 }
  validates :tokens_used, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
end
