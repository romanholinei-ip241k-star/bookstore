require "test_helper"

class OrderTest < ActiveSupport::TestCase
  setup do
    @book = create_book(price: 150, stock: 5)
    @cart = Cart.new({ cart: {} })
    @cart.add(@book, 2)
    @attributes = {
      customer_name: "Іван Петренко",
      email: "  IVAN@Example.COM ",
      phone: "+380 50 123 45 67",
      address: "Київ, вул. Хрещатик, 1"
    }
  end

  test "normalizes email and builds items from cart" do
    order = Order.new(@attributes)
    order.add_items_from_cart(@cart)

    assert order.valid?
    assert_equal "ivan@example.com", order.email
    assert_equal 300.to_d, order.total
    assert_equal 2, order.order_items.first.quantity
    assert_equal @book.price, order.order_items.first.unit_price
  end

  test "requires at least one item" do
    order = Order.new(@attributes)

    assert_not order.valid?
    assert_includes order.errors[:base], "Замовлення має містити хоча б одну книгу"
  end

  test "rejects quantity above stock" do
    order = Order.new(@attributes)
    order.order_items.build(book: @book, quantity: 99, unit_price: @book.price)

    assert_not order.valid?
    assert order.errors[:order_items].any? || order.order_items.first.errors[:quantity].any?
  end

  test "generates a public token and uses it in URLs" do
    order = Order.new(@attributes)
    order.add_items_from_cart(@cart)
    order.save!

    assert order.public_token.present?
    assert_equal order.public_token, order.to_param
    assert_match(/\AORD-\d{6}\z/, order.number)
  end

  test "validates phone format" do
    order = Order.new(@attributes.merge(phone: "abc"))
    order.add_items_from_cart(@cart)

    assert_not order.valid?
    assert order.errors[:phone].any?
  end

  test "cancelling an order releases the promo code usage" do
    promo = PromoCode.create!(code: "LIMIT1", discount_percent: 10, usage_limit: 1, used_count: 0)
    order = OrderPlacement.call(cart: @cart, attributes: @attributes, promo_code: promo)

    assert_equal 1, promo.reload.used_count

    order.cancel!

    assert_equal 0, promo.reload.used_count
  end
end
