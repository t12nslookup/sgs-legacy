class PreserveQuoteGroupMatrix < ActiveRecord::Migration[8.1]
  def change
    add_column :quote_groups, :matrix_id, :bigint
    reversible do |direction|
      direction.up { execute "UPDATE quote_snapshots SET pricing_imported = FALSE" }
    end
  end
end
