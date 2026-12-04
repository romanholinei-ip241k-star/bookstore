class AddStorefrontFieldsToBooks < ActiveRecord::Migration[7.1]
  def change
    add_column :books, :cover_key, :string
    add_column :books, :isbn, :string
    add_column :books, :publisher, :string
    add_column :books, :language, :string, default: "Українська", null: false
    add_column :books, :cover_type, :integer, default: 0, null: false
    add_column :books, :old_price, :decimal, precision: 8, scale: 2
    add_column :books, :featured, :boolean, default: false, null: false

    add_index :books, :featured
  end
end
