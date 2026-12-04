module ApplicationHelper
  def money(amount)
    "#{number_with_precision(amount, precision: 2, delimiter: ' ', separator: ',')} грн"
  end

  # Обкладинка: завантажене зображення → готова SVG-ілюстрація → кольоровий запасний варіант.
  def book_cover(book, size: :md)
    if book.cover_image.attached?
      content_tag :div, class: "cover cover-#{size}" do
        image_tag(book.cover_image, alt: "", loading: "lazy") + cover_caption(book)
      end
    elsif book.cover_key.present?
      content_tag :div, class: "cover cover-#{size}" do
        image_tag("covers/#{book.cover_key}.svg", alt: "", loading: "lazy") + cover_caption(book)
      end
    else
      color = book.cover_color.presence || "#4a6fa5"

      content_tag :div, class: "cover cover-#{size} cover-fallback", style: "--c: #{color}" do
        content_tag(:span, book.title.presence || "Нова книга", class: "cover-title") +
          content_tag(:span, cover_author_name(book), class: "cover-author")
      end
    end
  end

  def cover_caption(book)
    content_tag :div, class: "cover-caption" do
      content_tag(:span, book.title.presence || "Нова книга", class: "cover-title") +
        content_tag(:span, cover_author_name(book), class: "cover-author")
    end
  end

  # Для нової книги автора ще може не бути — не падаємо на прев'ю у формі.
  def cover_author_name(book)
    book.author&.name.presence || book.author_name.presence || "Автор не вказаний"
  end

  def order_status_class(order)
    "status status-#{order.status}"
  end

  def order_status_label(order)
    order.status_label
  end

  def free_shipping?(amount)
    amount.to_d >= Order::FREE_SHIPPING_THRESHOLD
  end

  def delivery_note(order)
    if order.free_shipping?
      "🚚 Безкоштовна доставка"
    else
      "Доставка оплачується за тарифом перевізника"
    end
  end

  def shipping_note(amount)
    if free_shipping?(amount)
      "Доставка безкоштовна."
    else
      "До безкоштовної доставки ще #{money(Order::FREE_SHIPPING_THRESHOLD - amount.to_d)}."
    end
  end

  def rating_stars(rating)
    return "".html_safe if rating.blank?

    full = rating.to_f.floor
    content_tag(:span, class: "stars") do
      safe_join(Array.new(5) { |index| content_tag(:span, "★", class: "star#{index < full ? " on" : ""}") })
    end
  end

  def format_rating(rating)
    number_with_precision(rating, precision: 1, separator: ",")
  end

  def rating_summary(book)
    return "".html_safe unless book.rated?

    content_tag(:span, class: "rating-summary") do
      rating_stars(book.rating_average) +
        content_tag(:span, " #{format_rating(book.rating_average)} · #{book.rating_count}", class: "rating-value")
    end
  end

  def nav_categories
    @nav_categories ||= Category.order(:name).limit(8)
  end

  def cover_key_label(key)
    key.to_s.tr("-", " ").capitalize
  end
end
