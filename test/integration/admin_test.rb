require "test_helper"

class AdminTest < ActionDispatch::IntegrationTest
  setup do
    @admin = create_user(name: "Адмін", email: "admin-test@example.com", role: :admin)
    @customer = create_user(name: "Покупець", email: "customer-test@example.com")
    @book = create_book(title: "Дюна", price: 100, stock: 5)
    @order = place_order(@customer, quantity: 2)
  end

  test "featured checkbox is visible in the book form" do
    log_in_as(@admin)

    get new_book_path

    assert_response :success
    assert_select "fieldset.promo-fieldset", /Хіт продажів/
    assert_select "input[type=checkbox][name='book[featured]']"
  end

  test "admin can mark a book as featured" do
    log_in_as(@admin)

    patch book_path(@book), params: { book: { featured: "1" } }

    assert_redirected_to book_path(@book)
    assert @book.reload.featured?
  end

  test "guest is redirected to login from admin area" do
    get admin_root_path

    assert_redirected_to login_path
  end

  test "customer cannot access admin area" do
    log_in_as(@customer)

    get admin_root_path

    assert_redirected_to root_path
    follow_redirect!
    assert_select ".flash-alert", /Недостатньо прав/
  end

  test "admin sees dashboard with statistics" do
    log_in_as(@admin)

    get admin_root_path

    assert_response :success
    assert_select "h1", /Адмін-панель/
    assert_select ".stat", minimum: 5
    assert_select ".stat .value", minimum: 5
    assert_select "table.compact", minimum: 1
  end

  test "admin sees orders list and filters by status" do
    log_in_as(@admin)

    get admin_orders_path
    assert_response :success
    assert_select "td", /#{@order.number}/

    get admin_orders_path(status: "cancelled")
    assert_response :success
    assert_select ".empty", /таким статусом немає/
  end

  test "admin updates order status" do
    log_in_as(@admin)

    patch admin_order_path(@order), params: { order: { status: "processing" } }

    assert_redirected_to admin_order_path(@order)
    assert @order.reload.processing?

    change = @order.status_changes.find_by(to_status: "processing")
    assert_equal "pending", change.from_status
    assert_equal @admin, change.user
    assert_equal "admin", change.source

    follow_redirect!
    assert_select ".order-history", /Історія замовлення/
    assert_match(/В обробці/, response.body)
    assert_match(/Адмін/, response.body)
  end

  test "admin rejects unknown status" do
    log_in_as(@admin)

    patch admin_order_path(@order), params: { order: { status: "teleported" } }

    assert_redirected_to admin_order_path(@order)
    assert @order.reload.pending?
  end

  test "cancelling an order restocks books" do
    log_in_as(@admin)
    assert_equal 3, @book.reload.stock

    patch admin_order_path(@order), params: { order: { status: "cancelled" } }

    assert_redirected_to admin_order_path(@order)
    assert @order.reload.cancelled?
    assert_equal 5, @book.reload.stock

    change = @order.status_changes.find_by(to_status: "cancelled")
    assert_equal "pending", change.from_status
    assert_equal @admin, change.user
    assert_equal "admin", change.source

    follow_redirect!
    assert_select ".flash-notice", /повернено на склад/
    assert_match(/Скасовано/, response.body)
  end

  test "cancelled order cannot be reopened" do
    log_in_as(@admin)

    patch admin_order_path(@order), params: { order: { status: "cancelled" } }
    patch admin_order_path(@order), params: { order: { status: "processing" } }

    assert_redirected_to admin_order_path(@order)
    assert @order.reload.cancelled?
    follow_redirect!
    assert_select ".flash-alert", /не можна відновити/
  end

  test "admin order page shows customer and items" do
    log_in_as(@admin)

    get admin_order_path(@order)

    assert_response :success
    assert_select "h1", /#{@order.number}/
    assert_select "h1 .order-number", @order.number
    assert_select "td", /Дюна/
    assert_select "form.status-form"
    assert_select ".order-admin-actions button", text: /Видалити замовлення/, count: 0
  end

  test "admin deletes a cancelled order" do
    log_in_as(@admin)
    @order.cancel!

    assert_difference("Order.count", -1) do
      delete admin_order_path(@order)
    end

    assert_redirected_to admin_orders_path
    assert_equal 0, OrderItem.where(order_id: @order.id).count

    follow_redirect!
    assert_select ".flash-notice", /видалено/
  end

  test "admin sees the books list with edit links" do
    log_in_as(@admin)

    get admin_books_path

    assert_response :success
    assert_select "h1", /Книги/
    assert_select "td", /Дюна/
    assert_select "a[href=?]", edit_book_path(@book)
  end

  test "admin can filter the books list to featured only" do
    featured = create_book(title: "Хітова книга", price: 100)
    featured.update!(featured: true)
    log_in_as(@admin)

    get admin_books_path(featured: "1")

    assert_response :success
    assert_select "td", /Хітова книга/
    assert_select "td", text: /Дюна/, count: 0
  end

  test "customer cannot open the admin books list" do
    log_in_as(@customer)

    get admin_books_path

    assert_redirected_to root_path
  end

  test "admin cannot delete an active order" do
    log_in_as(@admin)

    assert_no_difference("Order.count") do
      delete admin_order_path(@order)
    end

    assert_redirected_to admin_order_path(@order)
    follow_redirect!
    assert_select ".flash-alert", /лише скасоване/
  end

  test "customer cannot delete an order" do
    log_in_as(@customer)
    @order.cancel!

    assert_no_difference("Order.count") do
      delete admin_order_path(@order)
    end

    assert_redirected_to root_path
  end

  test "cancelled order page shows delete button" do
    log_in_as(@admin)
    @order.cancel!

    get admin_order_path(@order)

    assert_response :success
    assert_select "form[action=?]", admin_order_path(@order)
    assert_select ".order-admin-actions input[name=_method][value=delete]"
    assert_select ".order-admin-actions button", text: /Видалити замовлення/
  end

  private

  def place_order(user, quantity: 1)
    cart = Cart.new({ cart: {} })
    cart.add(@book, quantity)

    OrderPlacement.call(
      cart: cart,
      user: user,
      attributes: {
        customer_name: user.name,
        email: user.email,
        phone: "+380 50 123 45 67",
        address: "Київ, вул. Хрещатик, 1"
      }
    )
  end
end
