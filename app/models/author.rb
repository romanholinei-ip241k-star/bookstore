class Author < ApplicationRecord
  has_many :books, dependent: :restrict_with_error

  before_validation :normalize_name
  after_update :refresh_books_search_text, if: :saved_change_to_name?

  validates :name, presence: true, uniqueness: true, length: { maximum: 120 }

  private

  def normalize_name
    self.name = name.to_s.strip.squish
  end

  def refresh_books_search_text
    books.find_each do |book|
      book.update_columns(search_text: Book.search_text_for(book.title, name))
    end
  end
end
