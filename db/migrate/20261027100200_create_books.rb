class CreateBooks < ActiveRecord::Migration[7.1]
  def change
    create_table :books do |t|
      t.string :title, null: false
      t.text :description
      t.decimal :price, precision: 8, scale: 2, null: false
      t.integer :pages
      t.integer :year
      t.integer :stock, null: false, default: 0
      t.string :cover_color, default: "#4a6fa5"
      t.references :author, null: false, foreign_key: true
      t.references :category, null: false, foreign_key: true
      t.timestamps
    end
  end
end
