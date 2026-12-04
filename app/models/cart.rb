# Кошик зберігається в сесії як { "book_id" => quantity }.
# Це звичайний Ruby-клас (PORO), а не ActiveRecord-модель.
class Cart
  def initialize(session)
    @session = session
    @session[:cart] = (@session[:cart] || {}).to_h.stringify_keys
  end

  # Додає книгу, не перевищуючи залишок на складі.
  # Повертає фактично додану кількість (0 — якщо додати нічого).
  def add(book, quantity = 1)
    book = Book.find(book) unless book.is_a?(Book)
    requested = [quantity.to_s.to_i, 1].max
    current = [quantity_for(book), book.stock.to_i].min
    target = [current + requested, book.stock.to_i].min

    return 0 if target <= current

    @session[:cart][book_id_for(book)] = target
    target - current
  end

  # Встановлює кількість; 0 або менше — видаляє позицію.
  def set(book, quantity)
    book = Book.find(book) unless book.is_a?(Book)
    quantity = quantity.to_s.to_i

    if quantity <= 0
      remove(book)
      0
    else
      @session[:cart][book_id_for(book)] = [quantity, book.stock.to_i].min
    end
  end

  def remove(book)
    @session[:cart].delete(book_id_for(book))
  end

  def clear
    @session[:cart] = {}
  end

  # Масив пар [Book, quantity]. Прибирає видалені книги та зайві кількості.
  def items
    cart = @session[:cart]
    books = Book.where(id: cart.keys).index_by { |book| book.id.to_s }

    cart.keys.each do |id|
      book = books[id]
      if book.nil? || book.stock.to_i <= 0 || cart[id].to_s.to_i <= 0
        cart.delete(id)
      else
        cart[id] = cart[id].to_s.to_i.clamp(1, book.stock.to_i)
      end
    end

    cart.filter_map { |id, quantity| [books[id], quantity] if books[id] }
  end

  def count
    items.sum { |_book, quantity| quantity }
  end

  def total
    items.sum { |book, quantity| book.price * quantity }
  end

  def empty?
    items.empty?
  end

  def quantity_for(book)
    @session[:cart][book_id_for(book)].to_s.to_i
  end

  private

  def book_id_for(book)
    book.is_a?(Book) ? book.id.to_s : book.to_s
  end
end
