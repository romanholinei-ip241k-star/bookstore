require "test_helper"

class StorefrontTest < ActionDispatch::IntegrationTest
  setup do
    @book = create_book(title: "1984", author: create_author("Джордж Орвелл"), price: 289)
  end

  test "topbar shows delivery offer without fake support hours" do
    get root_path

    assert_response :success
    assert_select ".topbar", text: /Безкоштовна доставка/
    assert_select ".topbar", text: /Підтримка/, count: 0
  end

  test "catalog page renders" do
    get root_path

    assert_response :success
    assert_select "h1", /Знайдіть свою наступну/
    assert_select "article.card", 1
    assert_select "article.card h3", /1984/
  end

  test "search finds books by lowercase cyrillic author name" do
    get books_path(q: "орвелл")

    assert_response :success
    assert_select "article.card", 1
    assert_select "article.card h3", /1984/
  end

  test "category filter narrows the catalog" do
    other = create_book(title: "Дюна", category: create_category("Фантастика"))

    get books_path(category_id: @book.category_id)

    assert_response :success
    assert_select "article.card", 1
    assert_select "article.card h3", /1984/
    assert_no_match(/Дюна/, response.body)
  end

  test "sort by price ascending" do
    create_book(title: "Дорога", price: 1000)

    get books_path(sort: "price_asc")

    assert_response :success
    titles = css_select("article.card h3").map { |node| node.text.strip }
    assert_equal ["1984", "Дорога"], titles
  end

  test "book page renders details" do
    get book_path(@book)

    assert_response :success
    assert_select "h1", @book.title
    assert_select ".specs", /Сторінок/
    assert_select "form.button_to button", /Додати в кошик/
  end

  test "missing book returns 404" do
    get book_path(id: 0)

    assert_response :not_found
  end

  test "pagination splits a large catalog" do
    13.times { |i| create_book(title: "Книга #{i}") }

    get books_path

    assert_response :success
    assert_select "article.card", BooksController::PER_PAGE
    assert_select "nav.pagination", /Сторінка 1 з 2/
    assert_select "nav.pagination a[href*='page=2']", 1
    assert_equal 1, response.body.scan("page=2").size

    get books_path(page: 2)

    assert_response :success
    assert_select "article.card", 2
  end

  test "book card renders generated cover artwork" do
    create_book(title: "Дюна", cover_key: "duna")

    get books_path

    assert_response :success
    assert_select "article.card img[src*='covers/duna']", 1
  end

  test "book without artwork falls back to colored cover" do
    book = create_book(title: "Без ілюстрації", cover_key: nil, cover_color: "#123456")

    get book_path(book)

    assert_response :success
    assert_select ".cover-fallback[style*='#123456']"
  end

  test "featured books are highlighted on the home page" do
    create_book(title: "Хіт продажів", featured: true)

    get root_path

    assert_response :success
    assert_select ".featured h2", /Рекомендуємо/
    assert_select ".featured-grid article.card", minimum: 1
    assert_select ".badge-featured", /Хіт/
  end
end
