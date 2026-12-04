require "test_helper"

class PromoCodesTest < ActionDispatch::IntegrationTest
  setup do
    @admin = create_user(name: "Адмін", email: "promo-admin@example.com", role: :admin)
    @book = create_book(title: "Промо-книга", price: 100, stock: 5)
    post add_cart_path(book_id: @book.id)
  end

  test "guest applies a valid promo code at checkout" do
    PromoCode.create!(code: "SAVE10", discount_percent: 10, minimum_total: 50)

    post apply_promo_path, params: { promo_code: "save10" }

    assert_redirected_to new_order_path
    follow_redirect!
    assert_response :success
    assert_select ".promo-applied", /SAVE10/
    assert_match(/−10,00 грн/, response.body)

    post orders_path, params: {
      order: {
        customer_name: "Іван Петренко",
        email: "ivan@example.com",
        phone: "+380501234567",
        address: "Київ, вул. Хрещатик, 1"
      }
    }

    order = Order.last
    assert_redirected_to order_path(order)
    assert_equal 10.to_d, order.discount_amount
    assert_equal 90.to_d, order.total
    assert_equal "SAVE10", order.promo_code.code

    follow_redirect!
    assert_select ".discount-row", /SAVE10/
    assert_select "strong.price", /90,00 грн/
  end

  test "invalid promo code is rejected without touching the cart" do
    post apply_promo_path, params: { promo_code: "NOPE" }

    assert_redirected_to new_order_path
    follow_redirect!
    assert_select ".flash-alert", /недійсний/
    assert_select ".promo-form"
  end

  test "promo code below the minimum is rejected" do
    PromoCode.create!(code: "BIG", discount_percent: 10, minimum_total: 500)

    post apply_promo_path, params: { promo_code: "BIG" }

    assert_redirected_to new_order_path
    follow_redirect!
    assert_select ".flash-alert", /недійсний/
  end

  test "admin creates a promo code" do
    log_in_as(@admin)

    assert_difference("PromoCode.count", 1) do
      post admin_promo_codes_path, params: {
        promo_code: { code: "spring", discount_percent: 15, minimum_total: 0, active: "1" }
      }
    end

    assert_redirected_to admin_promo_codes_path
    promo = PromoCode.last
    assert_equal "SPRING", promo.code
    assert_equal 15, promo.discount_percent
  end

  test "admin updates a promo code" do
    promo = PromoCode.create!(code: "OLD", discount_percent: 10)
    log_in_as(@admin)

    patch admin_promo_code_path(promo), params: {
      promo_code: { discount_percent: 20, active: "0" }
    }

    assert_redirected_to admin_promo_codes_path
    promo.reload
    assert_equal 20, promo.discount_percent
    assert_not promo.active?
  end

  test "admin cannot delete a promo code used in orders" do
    promo = PromoCode.create!(code: "USED", discount_percent: 10)
    cart = Cart.new({ cart: {} })
    cart.add(@book, 1)
    OrderPlacement.call(
      cart: cart,
      attributes: {
        customer_name: "Іван Петренко",
        email: "ivan@example.com",
        phone: "+380501234567",
        address: "Київ"
      },
      promo_code: promo
    )

    log_in_as(@admin)
    delete admin_promo_code_path(promo)

    assert_redirected_to admin_promo_codes_path
    assert PromoCode.exists?(promo.id)
    follow_redirect!
    assert_select ".flash-alert", /не можна видалити/
  end

  test "customer cannot manage promo codes" do
    customer = create_user
    log_in_as(customer)

    get admin_promo_codes_path

    assert_redirected_to root_path
    assert_match(/лише адміністратору/, flash[:alert])
  end
end
