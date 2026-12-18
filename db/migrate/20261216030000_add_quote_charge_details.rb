class AddQuoteChargeDetails < ActiveRecord::Migration[8.1]
  def change
    add_column :quote_snapshots, :minimum_invoice, :decimal
    add_column :quote_snapshots, :minimum_sample, :decimal

    create_table :quote_turnarounds do |t|
      t.references :quote_snapshot, null: false, foreign_key: true
      t.decimal :turnaround_days
      t.decimal :surcharge
    end

    reversible do |direction|
      direction.up { execute "UPDATE quote_snapshots SET pricing_imported = FALSE" }
    end
  end
end
