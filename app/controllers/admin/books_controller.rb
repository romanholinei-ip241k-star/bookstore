module Admin
  class BooksController < BaseController
    def index
      @books = Book.with_attached_cover_image
                   .includes(:author, :category)
                   .order(created_at: :desc)
      @books = @books.search(params[:q]) if params[:q].present?
      @books = @books.where(featured: true) if params[:featured] == "1"

      @books_count = Book.count
      @featured_count = Book.where(featured: true).count
      @low_stock_count = Book.where("stock <= 3").count
    end
  end
end
