class AddUniquenessIndexToBookmarks < ActiveRecord::Migration[8.1]
  def change
    # Remove duplicate bookmarks, keeping the oldest one per (movie, list) pair
    execute <<~SQL
      DELETE FROM bookmarks
      WHERE id NOT IN (
        SELECT MIN(id) FROM bookmarks GROUP BY movie_id, list_id
      )
    SQL

    add_index :bookmarks, [:movie_id, :list_id], unique: true
  end
end
