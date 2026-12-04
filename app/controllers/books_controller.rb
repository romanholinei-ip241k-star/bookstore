class BooksController < ApplicationController
  PER_PAGE = 12

  before_action :require_admin, except: %i[index show]
  before_action :set_book, only: %i[edit update destroy]

  def index
    @categories = Category.order(:name)
    @category_counts = Book.group(:category_id).count

    scope = Book.with_attached_cover_image
                .includes(:author, :category, :reviews)
                .search(params[:q])
                .in_category(params[:category_id])
                .sorted(params[:sort])

    @total_books = scope.count
    @total_pages = [(@total_books.to_f / PER_PAGE).ceil, 1].max
    @page = params[:page].to_s.to_i.clamp(1, @total_pages)
    @books = scope.limit(PER_PAGE).offset((@page - 1) * PER_PAGE)

    @featured = Book.with_attached_cover_image
                    .includes(:author, :category, :reviews)
                    .where(featured: true)
                    .order(created_at: :desc)
                    .limit(4)
  end

  def show
    @book = Book.with_attached_cover_image
                .includes(:author, :category, reviews: :user)
                .find(params[:id])
    @review = Review.new
    @reviews = @book.reviews.select(&:approved?).sort_by(&:created_at).reverse
    @related = Book.with_attached_cover_image
                   .includes(:author, :category, :reviews)
                   .where(category_id: @book.category_id)
                   .where.not(id: @book.id)
                   .order(created_at: :desc)
                   .limit(4)
  end

  def new
    @book = Book.new(stock: 1, cover_color: "#4a6fa5", language: "Українська", cover_type: :paperback)
  end

  def create
    @book = Book.new(book_params)
    if @book.save
      redirect_to @book, notice: "Книгу «#{@book.title}» додано."
    else
      render :new, status: 422
    end
  end

  def edit; end

  def update
    @book.cover_image.purge if params.dig(:book, :remove_cover_image) == "1"

    if @book.update(book_params)
      redirect_to @book, notice: "Зміни збережено."
    else
      render :edit, status: 422
    end
  end

  def destroy
    if @book.destroy
      redirect_to books_path, notice: "Книгу видалено."
    else
      redirect_to @book, alert: "Не можна видалити: ця книга є в замовленнях."
    end
  end

  private

  def set_book
    @book = Book.find(params[:id])
  end

  def book_params
    params.require(:book).permit(
      :title, :author_name, :category_id, :price, :old_price, :stock,
      :pages, :year, :publisher, :isbn, :language, :cover_type,
      :cover_color, :cover_key, :cover_image, :featured, :description
    )
  end
end
