class CreateQuotePilot < ActiveRecord::Migration[8.1]
  def change
    create_table :quote_snapshots, id: :bigint do |t|
      t.bigint :quote_id, null: false
      t.integer :issue_number
      t.datetime :issued_at
      t.text :top_text
      t.text :bottom_text
      t.string :client_reference
      t.string :client_company
      t.string :client_contact
      t.string :client_phone
      t.string :client_fax
      t.string :quoter_name
      t.string :quoter_phone
      t.string :quoter_email
      t.datetime :extracted_at, null: false
    end

    create_table :quote_groups, id: :bigint do |t|
      t.references :quote_snapshot, null: false, foreign_key: true
      t.bigint :parent_group_id
      t.string :matrix_name
      t.string :group_name
      t.text :group_comment
      t.integer :sort_order
      t.integer :expected_no_of_samples
      t.integer :quote_as_group
      t.integer :expand_inline
      t.integer :quoteitem_count
    end

    create_table :quote_items, id: :bigint do |t|
      t.references :quote_group, null: false, foreign_key: true
      t.string :analysis
      t.string :technique
      t.integer :position
      t.decimal :quote_price, precision: 30, scale: 8
    end
  end
end
