require "test_helper"
require "stringio"

class BookStorefrontTest < ActiveSupport::TestCase
  test "available cover keys match generated svg files" do
    keys = Book.available_cover_keys

    assert_equal 25, keys.size
    assert_includes keys, "1984"
    assert_includes keys, "rails-book"
  end

  test "accepts a known cover key and rejects an unknown one" do
    assert build_book(cover_key: "duna").valid?

    book = build_book(cover_key: "no-such-cover")
    assert_not book.valid?
    assert book.errors[:cover_key].any?
  end

  test "builds the asset path for a cover key" do
    assert_equal "covers/duna.svg", build_book(cover_key: "duna").cover_asset_path
    assert_nil build_book(cover_key: nil).cover_asset_path
  end

  test "computes discount percent from old price" do
    book = build_book(price: 400, old_price: 500)
    assert book.on_sale?
    assert_equal 20, book.discount_percent

    assert_equal 0, build_book(price: 500, old_price: 500).discount_percent
    assert_equal 0, build_book(price: 500, old_price: nil).discount_percent
  end

  test "requires old price to be greater than current price" do
    book = build_book(price: 500, old_price: 400)

    assert_not book.valid?
    assert_includes book.errors[:old_price], "має бути більшою за поточну ціну"
    assert_includes book.errors.full_messages,
                    "Стара ціна має бути більшою за поточну ціну"
  end

  test "validates isbn format and language presence" do
    assert build_book(isbn: "978-617-12-0001-1").valid?

    invalid = build_book(isbn: "abc", language: "")
    assert_not invalid.valid?
    assert invalid.errors[:isbn].any?
    assert invalid.errors[:language].any?
  end

  test "exposes human readable cover type" do
    assert_equal "М'яка", build_book(cover_type: :paperback).cover_type_label
    assert_equal "Тверда", build_book(cover_type: :hardcover).cover_type_label
  end

  test "accepts a supported uploaded cover and rejects unsupported type" do
    book = build_book
    book.cover_image.attach(io: StringIO.new("png-data"), filename: "cover.png", content_type: "image/png")
    assert book.valid?

    bad = build_book
    bad.cover_image.attach(io: StringIO.new("gif-data"), filename: "cover.gif", content_type: "image/gif")
    assert_not bad.valid?
    assert_includes bad.errors[:cover_image], "має бути PNG, JPEG або WebP"
  end
end
