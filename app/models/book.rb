class Book < ApplicationRecord
  belongs_to :author
  belongs_to :category
  has_many :order_items, dependent: :restrict_with_error
  has_many :reviews, dependent: :destroy
  has_many :approved_reviews, -> { where(approved: true) }, class_name: "Review"
  has_one_attached :cover_image

  HEX_COLOR = /\A#(?:[0-9a-fA-F]{3}){1,2}\z/
  ISBN_FORMAT = /\A[\d\-\sXx]{10,17}\z/

  enum :cover_type, { paperback: 0, hardcover: 1 }

  attr_writer :author_name

  before_validation :assign_author
  before_save :refresh_search_text

  validates :title, presence: true, length: { maximum: 200 }
  validates :price, numericality: { greater_than: 0 }
  validates :stock, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validates :pages, numericality: { only_integer: true, greater_than: 0 }, allow_nil: true
  validates :year,
            numericality: {
              only_integer: true,
              greater_than: 0,
              less_than_or_equal_to: ->(_book) { Date.current.year + 1 }
            },
            allow_nil: true
  validates :cover_color, format: { with: HEX_COLOR }, allow_blank: true
  validates :author_name, presence: true
  validates :publisher, length: { maximum: 160 }, allow_blank: true
  validates :language, presence: true, length: { maximum: 60 }
  validates :isbn, format: { with: ISBN_FORMAT }, allow_blank: true
  validates :cover_key, inclusion: { in: ->(_book) { Book.available_cover_keys } }, allow_blank: true
  validate :old_price_must_exceed_price
  validate :acceptable_cover_image

  # Пошук за назвою або автором. Окрема колонка search_text нормалізує регістр
  # (у тому числі для кирилиці, де SQLite LOWER() не працює).
  scope :search, lambda { |query|
    term = query.to_s.strip.downcase
    next all if term.blank?

    escaped = sanitize_sql_like(term, "!")
    where("books.search_text LIKE ? ESCAPE '!'", "%#{escaped}%")
  }
  scope :in_category, ->(id) { id.present? ? where(category_id: id) : all }

  scope :sorted, lambda { |key|
    case key
    when "price_asc"  then order(price: :asc, title: :asc)
    when "price_desc" then order(price: :desc, title: :asc)
    when "title"      then order(title: :asc)
    else order(created_at: :desc, id: :desc)
    end
  }

  def self.available_cover_keys
    @available_cover_keys ||= Dir[Rails.root.join("app/assets/images/covers/*.svg")]
                                .map { |path| File.basename(path, ".svg") }
                                .sort
  end

  def self.search_text_for(title, author_name, isbn = nil)
    [title, author_name, isbn].compact.join(" ").downcase.squish
  end

  # Автор вводиться текстом; якщо такого ще немає — створюється.
  def author_name
    @author_name || author&.name
  end

  def in_stock?
    stock.to_i.positive?
  end

  def available_for?(quantity)
    stock.to_i >= quantity.to_i
  end

  def on_sale?
    discount_percent.positive?
  end

  def discount_percent
    return 0 if old_price.blank? || old_price.to_d <= price.to_d

    ((old_price.to_d - price.to_d) / old_price.to_d * 100).round
  end

  def cover_type_label
    hardcover? ? "Тверда" : "М'яка"
  end

  def cover_asset_path
    "covers/#{cover_key}.svg" if cover_key.present?
  end

  # Середній рейтинг лише схвалених відгуків. Якщо зв'язок уже завантажений,
  # рахуємо в пам'яті — це прибирає N+1 у каталозі.
  def rating_average
    approved = approved_reviews_list
    return nil if approved.empty?

    (approved.sum(&:rating).to_f / approved.size).round(1)
  end

  def rating_count
    approved_reviews_list.size
  end

  def rated?
    rating_count.positive?
  end

  private

  def approved_reviews_list
    if reviews.loaded?
      reviews.select(&:approved?)
    else
      reviews.approved.to_a
    end
  end

  def assign_author
    name = @author_name.to_s.strip.squish
    return if name.blank? || author&.name == name

    self.author = Author.find_or_create_by!(name: name)
  end

  def refresh_search_text
    self.search_text = self.class.search_text_for(title, author&.name, isbn)
  end

  def old_price_must_exceed_price
    return if old_price.blank? || price.blank?
    return if old_price.to_d > price.to_d

    errors.add(:old_price, "має бути більшою за поточну ціну")
  end

  def acceptable_cover_image
    return unless cover_image.attached?

    blob = cover_image.blob
    unless blob.content_type.in?(%w[image/png image/jpeg image/webp])
      errors.add(:cover_image, "має бути PNG, JPEG або WebP")
    end
    errors.add(:cover_image, "має бути не більшою за 5 МБ") if blob.byte_size > 5.megabytes
  end
end
