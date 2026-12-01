class MakeUserAddressNullable < ActiveRecord::Migration[8.1]
  def change
    change_column_null :users, :address_id, true
  end
end

