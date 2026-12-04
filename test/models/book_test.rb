require "test_helper"

class BookTest < ActiveSupport::TestCase
  test "valid book" do
    assert build_book.valid?
  end

  test "requires title, author, positive price and non-negative stock" do
    book = build_book(title: "", author_name: "", price: 0, stock: -1)

    assert_not book.valid?
    assert_includes book.errors[:title], "не може бути порожнім"
    assert_includes book.errors[:author_name], "вкажіть автора"
    assert book.errors[:price].any?
    assert book.errors[:stock].any?
  end

  test "creates a new author from author_name" do
    book = build_book(author: nil, author_name: "Новий Автор")

    assert_difference("Author.count", 1) { book.save! }
    assert_equal "Новий Автор", book.author.name
  end

  test "reuses an existing author with the same name" do
    author = create_author("Джордж Орвелл")
    book = build_book(author: nil, author_name: "Джордж Орвелл")

    assert_no_difference("Author.count") { book.save! }
    assert_equal author, book.author
  end

  test "search is case insensitive for cyrillic text" do
    book = create_book(title: "1984", author: create_author("Джордж Орвелл"))

    assert_includes Book.search("орвелл"), book
    assert_includes Book.search("ОРВЕЛЛ"), book
    assert_includes Book.search("1984"), book
  end

  test "search finds books by isbn" do
    book = create_book(title: "Дюна", isbn: "978-617-12-0006-6")

    assert_includes Book.search("617-12-0006"), book
  end

  test "search escapes SQL LIKE wildcards" do
    book = create_book(title: "100% Ruby")
    create_book(title: "Інша книга")

    assert_equal [book], Book.search("%").to_a
  end

  test "in_category filters books" do
    category = create_category("Фентезі")
    book = create_book(category: category)
    create_book

    assert_equal [book], Book.in_category(category.id).to_a
    assert_equal Book.count, Book.in_category(nil).count
  end

  test "sorted applies allowed sort orders" do
    cheap = create_book(title: "Дешева", price: 10)
    expensive = create_book(title: "Дорога", price: 1000)

    assert_equal [cheap, expensive], Book.sorted("price_asc").to_a
    assert_equal [expensive, cheap], Book.sorted("price_desc").to_a
    assert_equal [expensive, cheap], Book.sorted("unknown").to_a.first(2)
  end

  test "renaming an author refreshes searchable text" do
    author = create_author("Старий Автор")
    book = create_book(author: author)

    author.update!(name: "Новий Автор")

    assert_includes Book.search("новий автор"), book
    assert_not_includes Book.search("старий автор"), book
  end

  test "validates cover color format and publication year" do
    book = build_book(cover_color: "red", year: Date.current.year + 5)

    assert_not book.valid?
    assert book.errors[:cover_color].any?
    assert book.errors[:year].any?
  end
end
