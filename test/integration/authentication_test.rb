require "test_helper"

class AuthenticationTest < ActionDispatch::IntegrationTest
  test "user can sign up" do
    assert_difference("User.count", 1) do
      post signup_path, params: {
        user: {
          name: "Новий Покупець",
          email: "new@example.com",
          password: "password123",
          password_confirmation: "password123"
        }
      }
    end

    assert_redirected_to root_path
    follow_redirect!
    assert_select ".user-name", /Новий Покупець/
  end

  test "user can log in and log out" do
    user = create_user(name: "Іван", email: "ivan@example.com")

    log_in_as(user)
    assert_redirected_to root_path

    follow_redirect!
    assert_select ".user-name", /Іван/

    delete logout_path
    assert_redirected_to root_path

    follow_redirect!
    assert_select "a", /Увійти/
  end

  test "wrong password is rejected" do
    user = create_user(email: "ivan@example.com")

    post login_path, params: { email: user.email, password: "wrong-password" }

    assert_response 422
    assert_select ".flash-alert", /Невірний email або пароль/
  end

  test "guest cannot create a book" do
    get new_book_path

    assert_redirected_to login_path
  end

  test "admin can open the new book form with cover preview" do
    admin = create_user(role: :admin)
    log_in_as(admin)

    get new_book_path

    assert_response :success
    assert_select "form"
    assert_select ".cover-fallback"
    assert_select "select[name='book[cover_key]']"
  end

  test "admin can create and update a book" do
    admin = create_user(role: :admin)
    category = create_category("Фентезі")
    log_in_as(admin)

    assert_difference("Book.count", 1) do
      post books_path, params: {
        book: {
          title: "Нова книга",
          author_name: "Новий Автор",
          category_id: category.id,
          price: 250,
          stock: 4,
          pages: 320,
          year: 2020,
          cover_color: "#123456",
          description: "Опис нової книги"
        }
      }
    end

    book = Book.last
    assert_redirected_to book_path(book)
    assert_equal "Новий Автор", book.author.name

    patch book_path(book), params: { book: { stock: 10 } }
    assert_redirected_to book_path(book)
    assert_equal 10, book.reload.stock
  end

  test "customer cannot create a book" do
    customer = create_user(role: :customer)
    log_in_as(customer)

    assert_no_difference("Book.count") do
      post books_path, params: {
        book: {
          title: "Чужа книга",
          author_name: "Автор",
          category_id: create_category.id,
          price: 100,
          stock: 1
        }
      }
    end

    assert_redirected_to root_path
  end
end
