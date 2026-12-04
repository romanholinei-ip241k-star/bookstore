class CartController < ApplicationController
  def show
    @items = current_cart.items
  end

  def add
    book = Book.find(params[:book_id])
    added = current_cart.add(book)

    if added.positive?
      redirect_back fallback_location: cart_path,
                    notice: "«#{book.title}» додано в кошик (#{added} шт.)."
    elsif !book.in_stock?
      redirect_back fallback_location: root_path, alert: "Цієї книги немає в наявності."
    else
      redirect_back fallback_location: cart_path,
                    alert: "У кошику вже максимальна кількість цієї книги."
    end
  end

  def update
    book = Book.find(params[:book_id])
    requested = params[:quantity].to_s.to_i
    current_cart.set(book, requested)

    if requested > book.stock
      redirect_to cart_path, alert: "Доступно лише #{book.stock} шт. «#{book.title}»."
    else
      redirect_to cart_path, notice: "Кошик оновлено."
    end
  end

  def remove
    current_cart.remove(params[:book_id])
    redirect_to cart_path, notice: "Позицію видалено."
  end

  def clear
    current_cart.clear
    redirect_to cart_path, notice: "Кошик очищено."
  end
end
