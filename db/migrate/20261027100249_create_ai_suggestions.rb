class CreateAiSuggestions < ActiveRecord::Migration[8.0]
  def change
    create_table :ai_suggestions do |t|
      t.references :review, null: false, foreign_key: { on_delete: :cascade }, index: { unique: true }
      t.text :suggested_text, null: false
      t.string :sentiment_detected, limit: 30
      t.integer :tokens_used, null: false, default: 0
      t.string :model_used, limit: 50, null: false

      t.timestamps
    end
  end
end
