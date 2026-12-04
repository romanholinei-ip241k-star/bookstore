require "test_helper"

class CartFlowTest < ActionDispatch::IntegrationTest
  setup do
    @book = create_book(title: "1984", price: 100, stock: 3)
  end

  test "adding a book updates the cart" do
    post add_cart_path(book_id: @book.id)

    assert_redirected_to cart_path
    follow_redirect!
    assert_response :success
    assert_select "td", /1984/
    assert_select "tfoot", /100,00 грн/
  end

  test "quantity is capped by available stock" do
    5.times { post add_cart_path(book_id: @book.id) }

    get cart_path

    assert_response :success
    assert_select "input[name='quantity'][value='3']"
    assert_select ".muted", /максимум 3 шт/
  end

  test "updating quantity" do
    post add_cart_path(book_id: @book.id)
    patch update_cart_path(book_id: @book.id), params: { quantity: 2 }

    assert_redirected_to cart_path
    follow_redirect!
    assert_select "input[name='quantity'][value='2']"
  end

  test "removing a position" do
    post add_cart_path(book_id: @book.id)
    delete remove_cart_path(book_id: @book.id)

    follow_redirect!
    assert_select ".empty", /порожній/
  end

  test "clearing the cart" do
    post add_cart_path(book_id: @book.id)
    delete clear_cart_path

    follow_redirect!
    assert_select ".empty", /порожній/
  end

  test "cannot add a sold out book" do
    sold_out = create_book(title: "Фундація", stock: 0)

    post add_cart_path(book_id: sold_out.id)

    follow_redirect!
    assert_select ".flash-alert", /немає в наявності/
  end
end
