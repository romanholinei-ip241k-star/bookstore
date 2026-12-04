class CreatePromoCodes < ActiveRecord::Migration[7.1]
  def change
    create_table :promo_codes do |t|
      t.string :code, null: false
      t.integer :discount_percent, null: false
      t.decimal :minimum_total, precision: 10, scale: 2, default: "0.0", null: false
      t.integer :usage_limit
      t.integer :used_count, default: 0, null: false
      t.boolean :active, default: true, null: false
      t.datetime :expires_at

      t.timestamps
    end

    add_index :promo_codes, :code, unique: true

    add_reference :orders, :promo_code, null: true, foreign_key: true
    add_column :orders, :discount_amount, :decimal, precision: 10, scale: 2, default: "0.0", null: false
  end
end
