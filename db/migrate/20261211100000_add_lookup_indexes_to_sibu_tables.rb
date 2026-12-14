class AddLookupIndexesToSibuTables < ActiveRecord::Migration[8.0]
  def change
    add_index :sibu_sites, :domain
    add_index :sibu_pages, [:site_id, :path]
    add_index :sibu_images, :user_id
    add_index :sibu_documents, :user_id
  end
end
