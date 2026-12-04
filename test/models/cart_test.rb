require "test_helper"

class CartTest < ActiveSupport::TestCase
  setup do
    @book = create_book(price: 100, stock: 3)
    @session = { cart: {} }
    @cart = Cart.new(@session)
  end

  test "add clamps quantity to available stock" do
    assert_equal 3, @cart.add(@book, 10)
    assert_equal 3, @cart.quantity_for(@book)
    assert_equal 0, @cart.add(@book)
  end

  test "add returns zero for a book without stock" do
    sold_out = create_book(stock: 0)

    assert_equal 0, @cart.add(sold_out)
    assert @cart.empty?
  end

  test "set clamps quantity and removes on zero" do
    assert_equal 2, @cart.set(@book, 2)
    assert_equal 2, @cart.quantity_for(@book)

    assert_equal 3, @cart.set(@book, 99)
    assert_equal 3, @cart.quantity_for(@book)

    assert_equal 0, @cart.set(@book, 0)
    assert @cart.empty?
  end

  test "remove deletes the position" do
    @cart.add(@book)
    @cart.remove(@book)

    assert @cart.empty?
  end

  test "items drops books that no longer exist" do
    cart = Cart.new({ cart: { "999999" => 2 } })

    assert_empty cart.items
    assert cart.empty?
  end

  test "count and total use clamped quantities" do
    @cart.add(@book, 2)

    assert_equal 2, @cart.count
    assert_equal 200.to_d, @cart.total
  end

  test "clear empties the cart" do
    @cart.add(@book)
    @cart.clear

    assert @cart.empty?
    assert_equal 0, @cart.count
  end
end
