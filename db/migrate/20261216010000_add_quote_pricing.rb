class AddQuotePricing < ActiveRecord::Migration[8.1]
  def change
    add_column :quote_snapshots, :currency_string, :string
    add_column :quote_snapshots, :display_total, :integer
    add_column :quote_snapshots, :pricing_imported, :boolean, null: false, default: false
    add_column :quote_groups, :direct_price, :decimal
    change_column :quote_items, :quote_price, :decimal

    create_table :quote_price_breaks, id: :bigint do |t|
      t.references :quote_group, null: false, foreign_key: true
      t.decimal :break_level
      t.decimal :rate
    end
  end
end
