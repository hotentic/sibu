class AddEditorialFieldsToSibuPages < ActiveRecord::Migration[8.0]
  def change
    add_column :sibu_pages, :kind, :string
    add_column :sibu_pages, :published_at, :datetime
    add_column :sibu_pages, :categories, :jsonb, null: false, default: []
    add_index :sibu_pages, [:site_id, :kind, :published_at]
    add_index :sibu_pages, :categories, using: :gin
  end
end
