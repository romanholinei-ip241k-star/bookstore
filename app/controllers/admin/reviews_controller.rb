module Admin
  class ReviewsController < BaseController
    before_action :set_review, only: %i[update destroy]

    def index
      @reviews = Review.includes(:book, :user).recent
      case params[:status]
      when "pending" then @reviews = @reviews.pending
      when "approved" then @reviews = @reviews.approved
      end
      @pending_count = Review.pending.count
    end

    def update
      approved = ActiveModel::Type::Boolean.new.cast(params.dig(:review, :approved)) || false

      if @review.update(approved: approved)
        message = approved ? "Відгук схвалено й опубліковано." : "Відгук приховано."
        redirect_to admin_reviews_path, notice: message
      else
        redirect_to admin_reviews_path, alert: "Не вдалося оновити відгук."
      end
    end

    def destroy
      @review.destroy
      redirect_to admin_reviews_path, notice: "Відгук видалено."
    end

    private

    def set_review
      @review = Review.find(params[:id])
    end
  end
end
