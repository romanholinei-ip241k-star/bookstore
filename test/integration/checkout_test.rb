require "test_helper"

class CheckoutTest < ActionDispatch::IntegrationTest
  setup do
    @book = create_book(title: "1984", price: 100, stock: 5)
    post add_cart_path(book_id: @book.id)
  end

  test "checkout creates an order, decrements stock and clears the cart" do
    get new_order_path
    assert_response :success
    assert_select "h1", /Оформлення замовлення/
    assert_select ".summary", /Доставка/
    assert_select ".summary"
    assert_match(/тарифом перевізника/, response.body)

    assert_difference("Order.count", 1) do
      post orders_path, params: {
        order: {
          customer_name: "Іван Петренко",
          email: "ivan@example.com",
          phone: "+380501234567",
          address: "Київ, вул. Хрещатик, 1"
        }
      }
    end

    order = Order.last
    assert_redirected_to order_path(order)
    assert_equal 4, @book.reload.stock

    follow_redirect!
    assert_response :success
    assert_select "h1", /ORD-\d{6}/
    assert_select "td", /1984/
    assert_select "strong.price", /100,00 грн/
    assert_select ".delivery-note"
    assert_match(/тарифом перевізника/, response.body)

    get cart_path
    assert_select ".empty", /порожній/
  end

  test "invalid checkout keeps the cart and renders errors" do
    assert_no_difference("Order.count") do
      post orders_path, params: {
        order: { customer_name: "", email: "bad", phone: "x", address: "" }
      }
    end

    assert_response 422
    assert_select ".flash-alert"
    assert_equal 5, @book.reload.stock

    get cart_path
    assert_select "td", /1984/
  end

  test "empty cart redirects to the cart" do
    delete clear_cart_path
    get new_order_path

    assert_redirected_to cart_path
  end

  test "order page is available only by public token" do
    cart = Cart.new({ cart: {} })
    cart.add(@book, 2)
    order = OrderPlacement.call(cart: cart, attributes: {
      customer_name: "Іван Петренко",
      email: "ivan@example.com",
      address: "Київ"
    })

    get order_path(order)
    assert_response :success

    get "/orders/#{order.id}"
    assert_response :not_found
  end
end
