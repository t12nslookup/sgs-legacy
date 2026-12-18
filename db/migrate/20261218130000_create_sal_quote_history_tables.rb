class CreateSalQuoteHistoryTables < ActiveRecord::Migration[8.1]
  def up
    int = { precision: 38, scale: 0 }

    create_table "sal.subcontracttype", id: false do |t|
      t.decimal :subcontracttype_id, **int, null: false
      t.string :name, limit: 50
      t.decimal :expired, **int
      t.string :reportcode, limit: 3
      t.string :description, limit: 240
    end

    create_table "sal.product", id: false do |t|
      t.decimal :product_id, **int, null: false
      t.string :product_description, limit: 240, null: false
      t.decimal :stock_stock_code, **int, null: false
      t.string :supplier_order_code, limit: 240
      t.decimal :units_on_order, null: false
      t.decimal :lead_time, null: false
      t.decimal :unit_price, null: false
      t.decimal :cntct_contact_id, **int, null: false
      t.decimal :discontinued, **int, null: false
      t.decimal :quantity_per_order, null: false
      t.string :manufacturers_code, limit: 240
      t.decimal :standard_order_multiple, null: false
      t.decimal :created_by, **int, null: false
    end

    create_table "sal.company_group", id: false do |t|
      t.decimal :group_id, **int, null: false
      t.string :group_name, limit: 240, null: false
      t.decimal :expired, **int, null: false
      t.decimal :our_group, **int, null: false
    end

    create_table "sal.company_to_group", id: false do |t|
      t.decimal :company_to_group_id, **int, null: false
      t.decimal :group_group_id, **int, null: false
      t.decimal :company_company_id, **int, null: false
      t.datetime :when_created, precision: 0, null: false
      t.datetime :when_expired, precision: 0
    end

    create_table "sal.attempt_history", id: false do |t|
      t.decimal :history_id, **int, null: false
      t.decimal :parent_attempt, **int, null: false
      t.decimal :child_attempt, **int, null: false
      t.decimal :supercedes, **int, null: false
    end

    create_table "sal.attempt_to_correspondence", id: false do |t|
      t.decimal :a2c_id, **int, null: false
      t.decimal :correspondence_id, **int, null: false
      t.decimal :attempt_attempt_id, **int, null: false
      t.datetime :expired, precision: 0
    end

    create_table "sal.correspondence", id: false do |t|
      t.decimal :correspondence_id, **int, null: false
      t.datetime :created_date, precision: 0, null: false
      t.datetime :updated_at, precision: 0, null: false
    end

    create_table "sal.correspondence_note", id: false do |t|
      t.decimal :note_id, **int, null: false
      t.decimal :correspondence_id, **int, null: false
      t.string :creator, limit: 240, null: false
      t.datetime :created_date, precision: 0, null: false
      t.datetime :correspondence_date, precision: 0
      t.string :note, limit: 4000, null: false
      t.datetime :due_date, precision: 0
      t.string :attn_for, limit: 2000
      t.decimal :current_state, **int
      t.decimal :pinned, **int
    end

    create_table "sal.correspondence_state", id: false do |t|
      t.decimal :state_id, **int, null: false
      t.datetime :when_changed, precision: 0, null: false
      t.string :who_changed, limit: 240, null: false
      t.decimal :correspondence_note_id, **int, null: false
      t.decimal :current_state, **int, null: false
    end

    create_table "sal.correspondence_state_names", id: false do |t|
      t.decimal :state_id, **int, null: false
      t.string :state_name, limit: 240, null: false
      t.string :state_colour, limit: 240
    end

    {
      subcontracttype: :subcontracttype_id, product: :product_id, company_group: :group_id,
      company_to_group: :company_to_group_id, attempt_history: :history_id, attempt_to_correspondence: :a2c_id,
      correspondence: :correspondence_id, correspondence_note: :note_id, correspondence_state: :state_id,
      correspondence_state_names: :state_id
    }.each { |table, key| execute "ALTER TABLE sal.#{table} ADD PRIMARY KEY (#{key})" }

    add_index "sal.attempt_history", :parent_attempt
    add_index "sal.attempt_history", :child_attempt
    add_index "sal.attempt_to_correspondence", :attempt_attempt_id
    add_index "sal.correspondence_note", :correspondence_id
    add_index "sal.correspondence_state", :correspondence_note_id
    add_index "sal.company_to_group", :company_company_id

    if Rails.env.development?
      execute "GRANT SELECT ON sal.subcontracttype, sal.product, sal.company_group, sal.company_to_group, " \
              "sal.attempt_history, sal.attempt_to_correspondence, sal.correspondence, sal.correspondence_note, " \
              "sal.correspondence_state, sal.correspondence_state_names TO sgs_quote_pilot_reader"
    end
  end

  def down
    %w[subcontracttype product company_group company_to_group attempt_history attempt_to_correspondence
       correspondence correspondence_note correspondence_state correspondence_state_names].each do |table|
      drop_table "sal.#{table}"
    end
  end
end
