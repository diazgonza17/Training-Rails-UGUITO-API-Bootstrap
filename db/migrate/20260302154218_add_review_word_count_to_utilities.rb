class AddReviewWordCountToUtilities < ActiveRecord::Migration[6.1]
  def change
    add_column :utilities, :review_max_words, :integer, default: 50, null: false
  end
end
