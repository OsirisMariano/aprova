class CreateTenantSettings < ActiveRecord::Migration[8.0]
  def change
    create_table :tenant_settings do |t|
      t.references :tenant, null: false, foreign_key: { on_delete: :cascade }, index: { unique: true }
      t.string :telegram_chat_id, limit: 50
      t.string :telegram_verification_code, limit: 10
      t.boolean :auto_ai_response, null: false, default: true

      t.timestamps
    end
  end
end
