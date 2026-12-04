require "securerandom"

class AddPublicTokenToOrders < ActiveRecord::Migration[7.1]
  def up
    add_column :orders, :public_token, :string
    add_index :orders, :public_token, unique: true

    say_with_time "Generating public tokens for existing orders" do
      Order.reset_column_information
      Order.find_each do |order|
        order.update_columns(public_token: SecureRandom.urlsafe_base64(24))
      end
    end
  end

  def down
    remove_index :orders, :public_token
    remove_column :orders, :public_token
  end
end
