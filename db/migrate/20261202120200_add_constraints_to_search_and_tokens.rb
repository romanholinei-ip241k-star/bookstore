class AddConstraintsToSearchAndTokens < ActiveRecord::Migration[7.1]
  def change
    change_column_null :books, :search_text, false
    change_column_null :orders, :public_token, false
  end
end
