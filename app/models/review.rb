class Review < ApplicationRecord
  belongs_to :outlet
  has_one :ai_suggestion, dependent: :destroy

  ACTIONS = %w[redirected_google internal_feedback].freeze
  STATUSES = %w[pending replied archived].freeze

  COMMENT_MIN_LENGTH = 10
  COMMENT_MAX_LENGTH = 1_000

  enum :action_taken, { redirected_google: "redirected_google", internal_feedback: "internal_feedback" },
       validate: true
  enum :status, { pending: "pending", replied: "replied", archived: "archived" },
       default: :pending, validate: true

  validates :rating, presence: true,
                     numericality: { only_integer: true,
                                     greater_than_or_equal_to: 1,
                                     less_than_or_equal_to: 5 }
  validates :comment, length: { maximum: COMMENT_MAX_LENGTH }
  validate :comment_required_for_internal_feedback

  # Regra de negócio central do produto (PRD §4.1).
  def promoter?
    rating.to_i >= 4
  end

  def detractor?
    rating.to_i <= 3
  end

  private

  def comment_required_for_internal_feedback
    return unless internal_feedback?

    if comment.blank?
      errors.add(:comment, "é obrigatório no feedback privado")
    elsif comment.strip.length < COMMENT_MIN_LENGTH
      errors.add(:comment, "deve ter no mínimo #{COMMENT_MIN_LENGTH} caracteres")
    end
  end
end
