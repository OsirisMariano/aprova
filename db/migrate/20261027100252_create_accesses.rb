class CreateAccesses < ActiveRecord::Migration[8.0]
  def change
    create_table :accesses do |t|
      t.references :outlet, null: false, foreign_key: { on_delete: :cascade }
      t.string :ip_address, limit: 45
      t.string :user_agent, limit: 255

      t.timestamps
    end

    add_index :accesses, :created_at
    add_index :accesses, [ :ip_address, :created_at ], name: "idx_accesses_ip_created"
  end
end
