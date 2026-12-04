require "test_helper"

class OrderPlacementTest < ActiveSupport::TestCase
  setup do
    @book = create_book(price: 100, stock: 5)
    @cart = Cart.new({ cart: {} })
    @cart.add(@book, 2)
    @attributes = {
      customer_name: "Іван Петренко",
      email: "ivan@example.com",
      phone: "+380501234567",
      address: "Київ"
    }
  end

  test "creates an order and decrements stock" do
    order = nil

    assert_difference("Order.count", 1) do
      order = OrderPlacement.call(cart: @cart, attributes: @attributes)
    end

    assert_equal 3, @book.reload.stock
    assert_equal 2, order.order_items.first.quantity
    assert_equal 200.to_d, order.total
    assert_not order.free_shipping?
    assert_equal "pending", order.status_changes.first.to_status
    assert_nil order.status_changes.first.from_status
  end

  test "free shipping from the threshold" do
    book = create_book(price: 500, stock: 5)
    cart = Cart.new({ cart: {} })
    cart.add(book, 2)

    order = OrderPlacement.call(cart: cart, attributes: @attributes)

    assert_equal 1000.to_d, order.items_total
    assert_equal 1000.to_d, order.total
    assert order.free_shipping?
  end

  test "applies a promo code discount and increments the usage counter" do
    promo = PromoCode.create!(code: "SAVE10", discount_percent: 10, minimum_total: 100)

    order = OrderPlacement.call(cart: @cart, attributes: @attributes, promo_code: promo)

    assert_equal 200.to_d, order.items_total
    assert_equal 20.to_d, order.discount_amount
    assert_equal 180.to_d, order.total
    assert_equal promo, order.promo_code
    assert_equal 1, promo.reload.used_count
  end

  test "raises for an unknown promo code and keeps stock" do
    assert_no_difference("Order.count") do
      assert_raises(OrderPlacement::InvalidPromoCode) do
        OrderPlacement.call(cart: @cart, attributes: @attributes, promo_code: "NOPE")
      end
    end

    assert_equal 5, @book.reload.stock
  end

  test "raises when the promo code minimum is not met" do
    promo = PromoCode.create!(code: "BIG", discount_percent: 10, minimum_total: 500)

    assert_raises(OrderPlacement::InvalidPromoCode) do
      OrderPlacement.call(cart: @cart, attributes: @attributes, promo_code: promo)
    end

    assert_equal 0, promo.reload.used_count
  end

  test "rolls back everything when the order is invalid" do
    assert_no_difference("Order.count") do
      assert_raises(ActiveRecord::RecordInvalid) do
        OrderPlacement.call(cart: @cart, attributes: @attributes.merge(customer_name: ""))
      end
    end

    assert_equal 5, @book.reload.stock
  end

  test "raises when there is not enough stock" do
    book = @book
    fake_cart = Object.new
    fake_cart.define_singleton_method(:items) { [[book, 99]] }

    assert_raises(OrderPlacement::OutOfStock) do
      OrderPlacement.call(cart: fake_cart, attributes: @attributes)
    end

    assert_equal 5, @book.reload.stock
  end

  test "raises for an empty cart" do
    assert_raises(OrderPlacement::EmptyCart) do
      OrderPlacement.call(cart: Cart.new({ cart: {} }), attributes: @attributes)
    end
  end
end
