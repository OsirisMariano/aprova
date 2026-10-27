class CreateOutlets < ActiveRecord::Migration[8.0]
  def change
    create_table :outlets do |t|
      t.references :tenant, null: false, foreign_key: { on_delete: :cascade }
      t.string :name, limit: 150, null: false
      t.string :slug, limit: 100, null: false
      t.text :google_place_url, null: false
      t.text :logo_url

      t.timestamps
    end

    add_index :outlets, :slug, unique: true
  end
end
