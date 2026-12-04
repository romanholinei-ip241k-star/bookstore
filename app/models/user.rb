class User < ApplicationRecord
  has_secure_password
  has_many :orders, dependent: :nullify

  # customer — звичайний покупець, admin — керує каталогом
  enum :role, { customer: 0, admin: 1 }

  before_validation :normalize_email

  validates :name, presence: true, length: { maximum: 120 }
  validates :email, presence: true, uniqueness: true,
                    format: { with: URI::MailTo::EMAIL_REGEXP },
                    length: { maximum: 255 }
  validates :password, length: { minimum: 6 }, allow_nil: true

  # Чи купував користувач цю книгу (скасовані замовлення не рахуються).
  def purchased?(book)
    orders.where.not(status: :cancelled)
          .joins(:order_items)
          .where(order_items: { book_id: book.id })
          .exists?
  end

  private

  def normalize_email
    self.email = email.to_s.strip.downcase
  end
end
