class ReviewsController < ApplicationController
  before_action :require_login

  def create
    @book = Book.find(params[:book_id])

    unless current_user.purchased?(@book)
      redirect_to book_path(@book), alert: "Відгук можна залишити лише після покупки цієї книги."
      return
    end

    @review = @book.reviews.build(review_params)
    @review.user = current_user

    if @review.save
      redirect_to book_path(@book), notice: "Дякуємо! Відгук надіслано на модерацію."
    else
      redirect_to book_path(@book), alert: @review.errors.full_messages.to_sentence
    end
  end

  private

  def review_params
    params.require(:review).permit(:rating, :body)
  end
end
