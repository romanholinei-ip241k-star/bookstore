require "test_helper"

class ReviewTest < ActiveSupport::TestCase
  setup do
    @book = create_book(title: "Оцінки")
    @user = create_user
    @attrs = {
      book: @book,
      user: @user,
      rating: 5,
      body: "Чудова книга, раджу всім."
    }
  end

  test "is valid with a rating and body" do
    assert Review.new(@attrs).valid?
  end

  test "rejects a rating outside 1..5" do
    assert_not Review.new(@attrs.merge(rating: 0)).valid?
    assert_not Review.new(@attrs.merge(rating: 6)).valid?
  end

  test "requires a meaningful body" do
    review = Review.new(@attrs.merge(body: "ок"))

    assert_not review.valid?
    assert review.errors[:body].any?
  end

  test "allows one review per user and book" do
    Review.create!(@attrs)

    duplicate = Review.new(@attrs)
    assert_not duplicate.valid?
    assert duplicate.errors[:user_id].any?
  end

  test "approved scope filters unmoderated reviews" do
    approved = Review.create!(@attrs.merge(approved: true))
    Review.create!(@attrs.merge(user: create_user, approved: false))

    assert_equal [approved], Review.approved.to_a
  end
end
