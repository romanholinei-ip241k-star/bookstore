class OrderItem < ApplicationRecord
  belongs_to :order
  belongs_to :book

  validates :quantity, numericality: { only_integer: true, greater_than: 0 }
  validates :unit_price, numericality: { greater_than_or_equal_to: 0 }
  validates :book_id, uniqueness: { scope: :order_id }

  validate :quantity_within_stock, on: :create

  def subtotal
    unit_price * quantity
  end

  private

  def quantity_within_stock
    return if book.nil? || quantity.nil?

    errors.add(:quantity, "перевищує залишок на складі (#{book.stock} шт.)") if quantity > book.stock
  end
end
