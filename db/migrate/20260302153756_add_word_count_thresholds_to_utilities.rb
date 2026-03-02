class AddWordCountThresholdsToUtilities < ActiveRecord::Migration[6.1]
  def change
    add_column :utilities, :short_max_words, :integer, default: 50, null: false
    add_column :utilities, :medium_max_words, :integer, default: 100, null: false
  end
end
