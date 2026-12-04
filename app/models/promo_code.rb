class PromoCode < ApplicationRecord
  has_many :orders, dependent: :restrict_with_error

  before_validation :normalize_code

  validates :code, presence: true, uniqueness: true,
                   format: { with: /\A[A-Z0-9_-]{3,20}\z/, message: "може містити лише латинські літери, цифри, _ та -" }
  validates :discount_percent, numericality: { only_integer: true, greater_than: 0, less_than_or_equal_to: 90 }
  validates :minimum_total, numericality: { greater_than_or_equal_to: 0 }
  validates :usage_limit, numericality: { only_integer: true, greater_than: 0 }, allow_nil: true

  scope :available, lambda {
    where(active: true)
      .where("expires_at IS NULL OR expires_at > ?", Time.current)
      .where("usage_limit IS NULL OR used_count < usage_limit")
  }

  def available?
    active? &&
      (expires_at.nil? || expires_at.future?) &&
      (usage_limit.nil? || used_count < usage_limit)
  end

  def applicable_to?(amount)
    available? && amount.to_d >= minimum_total.to_d
  end

  def discount_for(amount)
    return 0.to_d unless applicable_to?(amount)

    discount = (amount.to_d * discount_percent / 100).round(2)
    [discount, amount.to_d].min
  end

  private

  def normalize_code
    self.code = code.to_s.strip.upcase
  end
end
