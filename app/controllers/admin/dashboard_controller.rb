module Admin
  class DashboardController < BaseController
    def index
      @books_count = Book.count
      @orders_count = Order.count
      @revenue = Order.where.not(status: :cancelled).sum(:total)
      @users_count = User.count
      @pending_orders = Order.where(status: %i[pending processing]).count

      @low_stock = Book.includes(:author, :category)
                       .where("stock <= ?", 3)
                       .order(:stock)
                       .limit(8)

      @recent_orders = Order.recent.limit(8)

      @top_items = OrderItem.joins(:order)
                            .where.not(orders: { status: :cancelled })
                            .includes(:book)
                            .group(:book_id)
                            .select("book_id, SUM(quantity) AS sold")
                            .order("sold DESC")
                            .limit(6)

      @status_counts = Order.group(:status).count
    end
  end
end
