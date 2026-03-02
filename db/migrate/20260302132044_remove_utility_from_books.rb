class RemoveUtilityFromBooks < ActiveRecord::Migration[6.1]
  def change
    remove_column :books, :utility_id, :bigint
  end
end
