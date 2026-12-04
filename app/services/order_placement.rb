# Оформлення замовлення в одній транзакції: перевірка залишків,
# створення позицій, зменшення складу. Якщо щось падає — усе відкочується.
class OrderPlacement
  class Error < StandardError; end
  class EmptyCart < Error; end
  class InvalidPromoCode < Error; end

  class OutOfStock < Error
    attr_reader :book

    def initialize(book)
      @book = book
      super("Недостатньо книг «#{book.title}» на складі. Доступно: #{book.stock} шт.")
    end
  end

  def self.call(cart:, attributes:, user: nil, promo_code: nil)
    new(cart: cart, attributes: attributes, user: user, promo_code: promo_code).call
  end

  def initialize(cart:, attributes:, user: nil, promo_code: nil)
    @cart = cart
    @attributes = attributes
    @user = user
    @promo_code = promo_code
  end

  def call
    ActiveRecord::Base.transaction do
      items = @cart.items
      raise EmptyCart, "Кошик порожній." if items.empty?

      books = Book.where(id: items.map { |book, _quantity| book.id }).lock.index_by(&:id)

      items.each do |book, quantity|
        locked = books.fetch(book.id)
        raise OutOfStock.new(locked) if quantity > locked.stock
      end

      order = Order.new(@attributes)
      order.user = @user
      items.each do |book, quantity|
        locked = books.fetch(book.id)
        order.order_items.build(book: locked, quantity: quantity, unit_price: locked.price)
      end

      promo = lock_promo_code
      items_total = order.items_total
      if @promo_code.present? && (promo.nil? || !promo.applicable_to?(items_total))
        raise InvalidPromoCode, "Промокод недійсний або не підходить до цього замовлення."
      end

      order.promo_code = promo
      order.discount_amount = promo ? promo.discount_for(items_total) : 0.to_d
      order.total = items_total - order.discount_amount
      order.save!
      order.record_status_change!(from: nil, to: order.status, source: "system")
      promo.update!(used_count: promo.used_count + 1) if promo

      items.each do |book, quantity|
        updated = Book.where(id: book.id)
                      .where("stock >= ?", quantity)
                      .update_all(["stock = stock - ?, updated_at = ?", quantity, Time.current])

        raise OutOfStock.new(book.reload) if updated.zero?
      end

      order
    end
  end

  private

  def lock_promo_code
    return if @promo_code.blank?
    return PromoCode.lock.find_by(id: @promo_code.id) if @promo_code.is_a?(PromoCode)

    PromoCode.lock.find_by(code: @promo_code.to_s.strip.upcase)
  end
end
