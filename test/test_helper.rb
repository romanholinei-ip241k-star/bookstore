ENV["RAILS_ENV"] ||= "test"
require_relative "../config/environment"
require "rails/test_help"

module StoreTestHelper
  def create_category(name = nil)
    Category.find_or_create_by!(name: name || "Категорія #{SecureRandom.hex(3)}")
  end

  def create_author(name = nil)
    Author.find_or_create_by!(name: name || "Автор #{SecureRandom.hex(3)}")
  end

  def build_book(overrides = {})
    author = overrides.delete(:author) { create_author }
    category = overrides.delete(:category) { create_category }

    Book.new({
      title: "Тестова книга",
      author: author,
      category: category,
      price: 100,
      stock: 5,
      pages: 100,
      year: 2000,
      cover_color: "#4a6fa5",
      description: "Тестовий опис"
    }.merge(overrides))
  end

  def create_book(overrides = {})
    build_book(overrides).tap(&:save!)
  end

  def create_user(overrides = {})
    User.create!({
      name: "Тестовий користувач",
      email: "user-#{SecureRandom.hex(4)}@example.com",
      password: "password123",
      password_confirmation: "password123"
    }.merge(overrides))
  end

  def log_in_as(user, password: "password123")
    post login_path, params: { email: user.email, password: password }
  end
end

class ActiveSupport::TestCase
  include StoreTestHelper
end
