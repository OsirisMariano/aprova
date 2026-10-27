class CreateTenants < ActiveRecord::Migration[8.0]
  def change
    create_table :tenants do |t|
      t.string :name, limit: 150, null: false
      t.string :email, limit: 255, null: false
      t.string :password_digest, null: false
      t.string :status, limit: 20, null: false, default: "active"

      t.timestamps
    end

    add_index :tenants, :email, unique: true
  end
end
