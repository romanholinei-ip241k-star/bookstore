require "test_helper"

class CustomerOrdersTest < ActionDispatch::IntegrationTest
  setup do
    @customer = create_user(name: "Олена", email: "olena-test@example.com")
    @other = create_user(name: "Інший", email: "other-test@example.com")
    @book = create_book(title: "Кобзар", price: 200, stock: 4)
    @order = place_order(@customer)
    @other_order = place_order(@other)
  end

  test "guest must log in to see order history" do
    get orders_path

    assert_redirected_to login_path
    follow_redirect!
    assert_select ".flash-alert", /Увійдіть/
  end

  test "customer sees only own orders" do
    log_in_as(@customer)

    get orders_path

    assert_response :success
    assert_select "h1", "Мої замовлення"
    assert_select "td", /#{@order.number}/
    assert_no_match(/#{@other_order.number}/, response.body)
  end

  test "order page shows status and totals" do
    log_in_as(@customer)

    get order_path(@order)

    assert_response :success
    assert_select "h1", /#{@order.number}/
    assert_select "h1 .order-number", @order.number
    assert_select ".status", /Нове/
    assert_select "td", /Кобзар/
    assert_select "strong.price", /200,00 грн/
    assert_select ".delivery-note"
    assert_match(/тарифом перевізника/, response.body)
    assert_equal "noindex, nofollow", response.headers["X-Robots-Tag"]
    assert_equal "no-store", response.headers["Cache-Control"]
  end

  test "order page marks free delivery from 1000" do
    expensive = create_book(title: "Дорога", price: 1000, stock: 2)
    cart = Cart.new({ cart: {} })
    cart.add(expensive, 1)
    order = OrderPlacement.call(
      cart: cart,
      user: @customer,
      attributes: {
        customer_name: @customer.name,
        email: @customer.email,
        phone: "+380 50 123 45 67",
        address: "Львів, вул. Личаківська, 42"
      }
    )
    log_in_as(@customer)

    get order_path(order)

    assert_response :success
    assert_select ".delivery-note.delivery-free"
    assert_match(/Безкоштовна доставка/, response.body)

    get orders_path
    assert_response :success
    assert_select "td", /Безкоштовна доставка/
  end

  test "guest must log in to view a customer's order" do
    get order_path(@order)

    assert_redirected_to login_path
    follow_redirect!
    assert_select ".flash-alert", /Увійдіть/
  end

  test "another customer cannot view someone else's order" do
    log_in_as(@other)

    get order_path(@order)

    assert_response :not_found
  end

  test "customer can cancel own pending order" do
    log_in_as(@customer)

    assert_difference -> { @book.reload.stock }, 1 do
      patch cancel_order_path(@order)
    end

    assert_redirected_to order_path(@order)
    assert @order.reload.cancelled?
    follow_redirect!
    assert_select ".flash-notice", /скасовано/

    change = @order.status_changes.find_by(to_status: "cancelled")
    assert_equal "pending", change.from_status
    assert_equal @customer, change.user
    assert_equal "customer", change.source
    assert_select ".order-history"
    assert_match(/Олена/, response.body)
  end

  test "customer cannot cancel someone else's order" do
    log_in_as(@other)

    assert_no_difference -> { @book.reload.stock } do
      patch cancel_order_path(@order)
    end

    assert_response :not_found
    assert @order.reload.pending?
  end

  test "completed order cannot be cancelled by customer" do
    log_in_as(@customer)
    @order.update!(status: :completed)

    assert_no_difference -> { @book.reload.stock } do
      patch cancel_order_path(@order)
    end

    assert_redirected_to order_path(@order)
    follow_redirect!
    assert_select ".flash-alert", /вже не можна скасувати/
    assert @order.reload.completed?
  end

  test "guest cannot cancel a customer's order" do
    assert_no_difference -> { @book.reload.stock } do
      patch cancel_order_path(@order)
    end

    assert_redirected_to login_path
    assert @order.reload.pending?
  end

  test "guest can cancel an order using its token" do
    guest_order = place_order(nil)

    assert_difference -> { @book.reload.stock }, 1 do
      patch cancel_order_path(guest_order)
    end

    assert_redirected_to order_path(guest_order)
    assert guest_order.reload.cancelled?
  end

  test "order page shows cancel button only while cancellable" do
    log_in_as(@customer)

    get order_path(@order)
    assert_select ".order-head-actions button", text: /Скасувати замовлення/

    @order.update!(status: :shipped)
    get order_path(@order)
    assert_select ".order-head-actions button", text: /Скасувати замовлення/, count: 0
  end

  test "order history shows empty state" do
    user = create_user(name: "Новачок", email: "newbie-test@example.com")
    log_in_as(user)

    get orders_path

    assert_response :success
    assert_select ".empty", /ще немає замовлень/
  end

  private

  def place_order(user = nil)
    cart = Cart.new({ cart: {} })
    cart.add(@book, 1)

    OrderPlacement.call(
      cart: cart,
      user: user,
      attributes: {
        customer_name: user&.name || "Гість",
        email: user&.email || "guest-test@example.com",
        phone: "+380 50 123 45 67",
        address: "Львів, вул. Личаківська, 42"
      }
    )
  end
end
