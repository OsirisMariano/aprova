class Review < ApplicationRecord
  belongs_to :outlet
  has_one :ai_suggestion, dependent: :destroy

  ACTIONS = %w[redirected_google internal_feedback].freeze
  STATUSES = %w[pending replied archived].freeze
  STATUS_LABELS = { "pending" => "Pendente", "replied" => "Respondido", "archived" => "Arquivado" }.freeze

  COMMENT_MIN_LENGTH = 10
  COMMENT_MAX_LENGTH = 1_000
  RATE_LIMIT_WINDOW = 15.minutes

  enum :action_taken, { redirected_google: "redirected_google", internal_feedback: "internal_feedback" },
       validate: true
  enum :status, { pending: "pending", replied: "replied", archived: "archived" },
       default: :pending, validate: true

  scope :recent_from_ip, ->(outlet_id, ip_address, window: RATE_LIMIT_WINDOW) {
    where(outlet_id: outlet_id, ip_address: ip_address)
      .where("created_at >= ?", window.ago)
  }

  def self.rate_limited?(outlet_id:, ip_address:, window: RATE_LIMIT_WINDOW)
    return false if outlet_id.blank? || ip_address.blank?

    recent_from_ip(outlet_id, ip_address, window: window).exists?
  end

  validates :rating, presence: true,
                     numericality: { only_integer: true,
                                     greater_than_or_equal_to: 1,
                                     less_than_or_equal_to: 5 }
  validates :comment, length: { maximum: COMMENT_MAX_LENGTH }
  validates :customer_name, length: { maximum: 100 }, allow_blank: true
  validates :customer_contact, length: { maximum: 100 }, allow_blank: true
  validates :ip_address, length: { maximum: 45 }, allow_blank: true
  validate :action_taken_matches_rating
  validate :comment_required_for_internal_feedback

  before_validation :normalize_customer_contact

  # Regra de negócio central do produto (PRD §4.1).
  def promoter?
    rating.is_a?(Integer) && (4..5).cover?(rating)
  end

  def detractor?
    rating.is_a?(Integer) && (1..3).cover?(rating)
  end

  # Rótulo de negócio exibido na interface (evita expor o valor cru do enum).
  def status_label
    STATUS_LABELS.fetch(status, status.to_s.humanize)
  end

  private

  def normalize_customer_contact
    digits = customer_contact.to_s.gsub(/\D/, "")
    if digits.blank?
      self.customer_contact = nil
    elsif digits.start_with?("55") && digits.length >= 12
      self.customer_contact = digits
    else
      self.customer_contact = "55#{digits}"
    end
  end

  def action_taken_matches_rating
    return unless rating.is_a?(Integer) && action_taken.present?

    if promoter? && !redirected_google?
      errors.add(:action_taken, "deve ser redirected_google para notas 4 ou 5")
    elsif detractor? && !internal_feedback?
      errors.add(:action_taken, "deve ser internal_feedback para notas de 1 a 3")
    end
  end

  def comment_required_for_internal_feedback
    return unless internal_feedback?

    if comment.blank?
      errors.add(:comment, "é obrigatório no feedback privado")
    elsif comment.strip.length < COMMENT_MIN_LENGTH
      errors.add(:comment, "deve ter no mínimo #{COMMENT_MIN_LENGTH} caracteres")
    end
  end
end
