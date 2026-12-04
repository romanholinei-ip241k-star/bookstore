require "test_helper"

class OrderStatusTest < ActiveSupport::TestCase
  setup do
    @book = create_book(price: 100, stock: 5)
    @cart = Cart.new({ cart: {} })
    @cart.add(@book, 2)
    @attributes = {
      customer_name: "Іван Петренко",
      email: "ivan@example.com",
      phone: "+380 50 123 45 67",
      address: "Київ, вул. Хрещатик, 1"
    }
  end

  test "new orders default to pending status" do
    order = OrderPlacement.call(cart: @cart, attributes: @attributes)

    assert order.pending?
    assert_equal "Нове", order.status_label
    assert order.cancellable?
  end

  test "order can be attached to a user" do
    user = create_user
    order = OrderPlacement.call(cart: @cart, attributes: @attributes, user: user)

    assert_equal user, order.user
    assert_includes user.orders, order
  end

  test "cancel restores book stock and marks order cancelled" do
    order = OrderPlacement.call(cart: @cart, attributes: @attributes)
    assert_equal 3, @book.reload.stock

    order.cancel!

    assert order.cancelled?
    assert_equal 5, @book.reload.stock
    assert_not order.cancellable?
  end

  test "completed order cannot be cancelled" do
    order = OrderPlacement.call(cart: @cart, attributes: @attributes)
    order.update!(status: :completed)

    assert_raises(RuntimeError) { order.cancel! }
    assert order.reload.completed?
  end

  test "status labels are translated" do
    assert_equal "В обробці", Order::STATUS_LABELS.fetch("processing")
    assert_equal "Скасовано", Order::STATUS_LABELS.fetch("cancelled")
  end
end
