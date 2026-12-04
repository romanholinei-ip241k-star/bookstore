require "test_helper"

class ReviewsTest < ActionDispatch::IntegrationTest
  setup do
    @book = create_book(title: "Книга для відгуків", price: 150)
    @customer = create_user(name: "Марія", email: "maria@example.com")
    @admin = create_user(name: "Адмін", email: "reviews-admin@example.com", role: :admin)
  end

  test "guest cannot submit a review" do
    post book_reviews_path(@book), params: { review: { rating: 5, body: "Дуже добре" } }

    assert_redirected_to login_path
    assert_equal 0, Review.count
  end

  test "customer submits a review that waits for moderation" do
    place_order(@customer)
    log_in_as(@customer)

    assert_difference("Review.count", 1) do
      post book_reviews_path(@book), params: {
        review: { rating: 4, body: "Цікава книжка, легко читається." }
      }
    end

    review = Review.last
    assert_redirected_to book_path(@book)
    assert_equal @customer, review.user
    assert_equal 4, review.rating
    assert_not review.approved?

    follow_redirect!
    assert_select ".flash-notice", /модерацію/
    assert_match(/Ви вже залишили відгук/, response.body)
    assert_no_match(/легко читається/, response.body)
  end

  test "customer without a purchase cannot submit a review" do
    log_in_as(@customer)

    assert_no_difference("Review.count") do
      post book_reviews_path(@book), params: {
        review: { rating: 5, body: "Хочу залишити відгук без покупки." }
      }
    end

    assert_redirected_to book_path(@book)
    follow_redirect!
    assert_select ".flash-alert", /після покупки/
  end

  test "cancelled order does not count as a purchase" do
    order = place_order(@customer)
    order.cancel!
    log_in_as(@customer)

    assert_no_difference("Review.count") do
      post book_reviews_path(@book), params: {
        review: { rating: 5, body: "Скасоване замовлення не дає права на відгук." }
      }
    end

    follow_redirect!
    assert_select ".flash-alert", /після покупки/
  end

  test "book page hides the review form from non-buyers" do
    log_in_as(@customer)

    get book_path(@book)

    assert_response :success
    assert_no_match(/Залишити відгук/, response.body)
    assert_match(/лише покупці цієї книги/, response.body)
  end

  test "approved reviews appear on the book page with the average rating" do
    Review.create!(
      book: @book,
      user: @customer,
      rating: 5,
      body: "Найкраща покупка цього року.",
      approved: true
    )

    get book_path(@book)

    assert_response :success
    assert_select ".detail-rating .stars", minimum: 1
    assert_match(/5,0 · 1/, response.body)
    assert_match(/Найкраща покупка цього року/, response.body)
  end

  test "customer cannot review the same book twice" do
    Review.create!(
      book: @book,
      user: @customer,
      rating: 5,
      body: "Перший відгук покупця.",
      approved: true
    )
    place_order(@customer)
    log_in_as(@customer)

    assert_no_difference("Review.count") do
      post book_reviews_path(@book), params: { review: { rating: 3, body: "Другий відгук" } }
    end

    follow_redirect!
    assert_select ".flash-alert", /вже залишив відгук/
  end

  test "admin approves a pending review" do
    review = Review.create!(
      book: @book,
      user: @customer,
      rating: 5,
      body: "Відгук на модерацію.",
      approved: false
    )
    log_in_as(@admin)

    get admin_reviews_path
    assert_response :success
    assert_select ".admin-review", /Відгук на модерацію/

    patch admin_review_path(review), params: { review: { approved: true } }

    assert_redirected_to admin_reviews_path
    assert review.reload.approved?

    follow_redirect!
    assert_select ".flash-notice", /схвалено/
  end

  test "admin hides an approved review" do
    review = Review.create!(
      book: @book,
      user: @customer,
      rating: 5,
      body: "Опублікований відгук.",
      approved: true
    )
    log_in_as(@admin)

    patch admin_review_path(review), params: { review: { approved: false } }

    assert_redirected_to admin_reviews_path
    assert_not review.reload.approved?
  end

  test "customer cannot moderate reviews" do
    log_in_as(@customer)

    get admin_reviews_path

    assert_redirected_to root_path
  end

  private

  def place_order(user)
    cart = Cart.new({ cart: {} })
    cart.add(@book, 1)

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
