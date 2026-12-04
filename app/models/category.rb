class Category < ApplicationRecord
  has_many :books, dependent: :restrict_with_error

  before_validation :normalize_name

  validates :name, presence: true, uniqueness: true, length: { maximum: 80 }

  private

  def normalize_name
    self.name = name.to_s.strip.squish
  end
end
