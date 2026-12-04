class CreateOrders < ActiveRecord::Migration[7.1]
  def change
    create_table :orders do |t|
      t.string :customer_name, null: false
      t.string :email, null: false
      t.string :phone
      t.string :address, null: false
      t.decimal :total, precision: 10, scale: 2, null: false, default: 0
      t.timestamps
    end
  end
end
