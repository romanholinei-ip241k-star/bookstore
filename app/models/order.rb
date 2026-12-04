class Order < ApplicationRecord
  has_secure_token :public_token

  # Безкоштовна доставка для замовлень від цієї суми.
  FREE_SHIPPING_THRESHOLD = 1000

  STATUS_LABELS = {
    "pending" => "Нове",
    "processing" => "В обробці",
    "shipped" => "Відправлено",
    "completed" => "Виконано",
    "cancelled" => "Скасовано"
  }.freeze

  belongs_to :user, optional: true
  belongs_to :promo_code, optional: true
  has_many :order_items, dependent: :destroy, inverse_of: :order
  has_many :status_changes, -> { chronological }, class_name: "OrderStatusChange",
                              dependent: :destroy, inverse_of: :order
  has_many :books, through: :order_items

  enum :status, { pending: 0, processing: 1, shipped: 2, completed: 3, cancelled: 4 }

  before_validation :normalize_email

  validates :customer_name, presence: true, length: { maximum: 120 }
  validates :email, presence: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :phone, format: { with: /\A[+\d\s()\-]{7,20}\z/ }, allow_blank: true
  validates :address, presence: true, length: { maximum: 500 }
  validates :total, numericality: { greater_than_or_equal_to: 0 }
  validates :discount_amount, numericality: { greater_than_or_equal_to: 0 }
  validates :public_token, uniqueness: true, allow_nil: true

  validate :must_have_items, on: :create

  scope :recent, -> { order(created_at: :desc) }

  # Створює позиції замовлення з кошика (масив пар [Book, quantity]).
  def add_items_from_cart(cart)
    cart.items.each do |book, quantity|
      order_items.build(book: book, quantity: quantity, unit_price: book.price)
    end
    self.total = items_total
  end

  # Сума товарів у замовленні.
  def items_total
    order_items.to_a.sum(&:subtotal)
  end

  def free_shipping?
    total.to_d >= FREE_SHIPPING_THRESHOLD
  end

  def promo_discount?
    discount_amount.to_d.positive?
  end

  # Людинозрозумілий номер для листів та інтерфейсу.
  def number
    "ORD-#{id.to_s.rjust(6, '0')}" if persisted?
  end

  # У публічному URL використовуємо токен, а не послідовний id.
  def to_param
    public_token.presence || super
  end

  def status_label
    STATUS_LABELS.fetch(status, status)
  end

  def cancellable?
    pending? || processing?
  end

  # Скасування повертає книги на склад в одній транзакції.
  # Блокування рядка захищає від подвійного повернення залишків
  # при одночасних запитах (подвійний клік, повторний PATCH).
  def cancel!(actor: nil, source: "system")
    with_lock do
      raise "Замовлення вже не можна скасувати" unless cancellable?

      previous_status = status
      order_items.includes(:book).each do |item|
        Book.where(id: item.book_id).update_all(["stock = stock + ?", item.quantity])
      end
      update!(status: :cancelled)
      release_promo_usage!
      record_status_change!(from: previous_status, to: "cancelled", actor: actor, source: source)
    end
  end

  def record_status_change!(from:, to:, actor: nil, source: "system", note: nil)
    status_changes.create!(
      from_status: from,
      to_status: to.to_s,
      user: actor,
      source: source,
      note: note
    )
  end

  private

  # Скасоване замовлення не має «з'їдати» ліміт використання промокоду.
  def release_promo_usage!
    return if promo_code_id.blank?

    PromoCode.where(id: promo_code_id).where("used_count > 0")
             .update_all("used_count = used_count - 1")
  end

  def normalize_email
    self.email = email.to_s.strip.downcase
  end

  def must_have_items
    errors.add(:base, "Замовлення має містити хоча б одну книгу") if order_items.empty?
  end
end
