class AddStatusAndUserToOrders < ActiveRecord::Migration[7.1]
  def change
    add_column :orders, :status, :integer, default: 0, null: false
    add_reference :orders, :user, foreign_key: true, null: true
    add_index :orders, :status
  end
end
