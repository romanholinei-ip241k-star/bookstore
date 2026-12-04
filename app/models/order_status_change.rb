class OrderStatusChange < ApplicationRecord
  SOURCES = %w[system admin customer].freeze

  belongs_to :order
  belongs_to :user, optional: true

  validates :from_status, inclusion: { in: Order::STATUS_LABELS.keys }, allow_nil: true
  validates :to_status, inclusion: { in: Order::STATUS_LABELS.keys }
  validates :source, inclusion: { in: SOURCES }

  scope :chronological, -> { order(created_at: :asc, id: :asc) }

  def from_label
    from_status.present? ? Order::STATUS_LABELS.fetch(from_status, from_status) : nil
  end

  def to_label
    Order::STATUS_LABELS.fetch(to_status, to_status)
  end

  def actor_label
    return user.name if user.present?

    case source
    when "admin" then "Адміністратор"
    when "customer" then "Покупець"
    else "Система"
    end
  end
end
