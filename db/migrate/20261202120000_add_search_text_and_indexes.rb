class AddSearchTextAndIndexes < ActiveRecord::Migration[7.1]
  def up
    add_column :books, :search_text, :string
    add_index :books, :search_text

    add_index :authors, :name, unique: true
    add_index :order_items, %i[order_id book_id], unique: true

    say_with_time "Backfilling books.search_text" do
      Book.reset_column_information
      Book.includes(:author).find_each do |book|
        book.update_columns(search_text: "#{book.title} #{book.author.name}".downcase.squish)
      end
    end
  end

  def down
    remove_index :order_items, column: %i[order_id book_id]
    remove_index :authors, :name
    remove_index :books, :search_text
    remove_column :books, :search_text
  end
end
