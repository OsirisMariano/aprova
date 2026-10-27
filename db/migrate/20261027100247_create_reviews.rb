class CreateReviews < ActiveRecord::Migration[8.0]
  def change
    create_table :reviews do |t|
      t.references :outlet, null: false, foreign_key: { on_delete: :cascade }
      t.integer :rating, null: false
      t.string :action_taken, limit: 20, null: false
      t.text :comment
      t.string :customer_name, limit: 100
      t.string :customer_contact, limit: 100
      t.string :status, limit: 20, null: false, default: "pending"
      t.string :ip_address, limit: 45

      t.timestamps
    end

    add_index :reviews, :rating
    add_index :reviews, :status
    add_index :reviews, :created_at
    add_index :reviews, [ :outlet_id, :ip_address, :created_at ], name: "idx_reviews_outlet_ip_created"
  end
end
