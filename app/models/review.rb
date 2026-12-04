class Review < ApplicationRecord
  belongs_to :book
  belongs_to :user

  RATING_RANGE = (1..5).freeze

  validates :rating, presence: true, inclusion: { in: RATING_RANGE }
  validates :body, presence: true, length: { minimum: 5, maximum: 2000 }
  validates :user_id, uniqueness: { scope: :book_id, message: "вже залишив відгук про цю книгу" }

  scope :approved, -> { where(approved: true) }
  scope :pending, -> { where(approved: false) }
  scope :recent, -> { order(created_at: :desc) }
end
