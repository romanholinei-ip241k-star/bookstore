class CreateOrderStatusChanges < ActiveRecord::Migration[7.1]
  def change
    create_table :order_status_changes do |t|
      t.references :order, null: false, foreign_key: true
      t.references :user, null: true, foreign_key: true
      t.string :from_status
      t.string :to_status, null: false
      t.string :source, null: false, default: "system"
      t.text :note

      t.timestamps
    end

    add_index :order_status_changes, %i[order_id created_at]
  end
end
