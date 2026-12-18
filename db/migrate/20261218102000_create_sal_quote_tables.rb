class CreateSalQuoteTables < ActiveRecord::Migration[8.1]
  def up
    create_table "sal.quotes", id: false do |t|
      t.decimal :quote_id, precision: 38, scale: 0, null: false
      t.decimal :current_attempt, precision: 38, scale: 0
      t.decimal :current_state, precision: 38, scale: 0
      t.decimal :job_number, precision: 38, scale: 0
      t.decimal :sub_contracted, precision: 38, scale: 0
      t.datetime :creation_date, precision: 0, null: false
      t.decimal :cntct_contact_id, precision: 38, scale: 0, null: false
      t.decimal :contact_view_id, precision: 38, scale: 0, null: false
      t.datetime :first_job_date, precision: 0
    end
    execute "ALTER TABLE sal.quotes ADD PRIMARY KEY (quote_id)"

    create_table "sal.attempts", id: false do |t|
      t.decimal :attempt_id, precision: 38, scale: 0, null: false
      t.string :quoter, limit: 240, null: false
      t.datetime :accessed_time, precision: 0, null: false
      t.decimal :quote_style, precision: 38, scale: 0
      t.decimal :quote_media, precision: 38, scale: 0
      t.string :top_text, limit: 1500
      t.string :bottom_text, limit: 1500
      t.decimal :current_state, precision: 38, scale: 0, null: false
      t.decimal :quote_quote_id, precision: 38, scale: 0, null: false
      t.decimal :stage1_days, precision: 38, scale: 0
      t.decimal :stage2_days, precision: 38, scale: 0
      t.decimal :stage2_percent
      t.decimal :stage3_days, precision: 38, scale: 0
      t.decimal :stage3_percent
      t.decimal :template_template_id_footer, precision: 38, scale: 0
      t.decimal :quote_style_version, precision: 38, scale: 0
      t.decimal :display_total, precision: 38, scale: 0
      t.string :client_reference, limit: 240
      t.decimal :append_expanded_suites, precision: 38, scale: 0
      t.decimal :append_method_statements, precision: 38, scale: 0
      t.decimal :append_full_termsi
      t.decimal :issue_number, precision: 38, scale: 0
      t.decimal :cntct_contact_id
      t.decimal :append_quote_contents
      t.decimal :append_quote_summary
      t.decimal :minimum_invoice
      t.decimal :minimum_sample
      t.decimal :incremental_quote, null: false
      t.string :append_full_terms, limit: 5
    end
    execute "ALTER TABLE sal.attempts ADD PRIMARY KEY (attempt_id)"

    create_table "sal.quotegroup", id: false do |t|
      t.decimal :quotegroup_id, null: false
      t.string :group_name, limit: 240, null: false
      t.decimal :attempt_attempt_id, precision: 38, scale: 0, null: false
      t.decimal :matrix_matrix_id, precision: 38, scale: 0, null: false
      t.decimal :sort_order, null: false
      t.decimal :suite_suite_id, precision: 38, scale: 0
      t.decimal :created_by, null: false
      t.datetime :expired, precision: 0
      t.decimal :quote_as_group
      t.string :group_comment, limit: 240
      t.decimal :expand_inline
      t.string :associated_text, limit: 240
      t.decimal :expected_no_of_samples
      t.decimal :quoteitem_count
      t.decimal :parent_quotegroup
    end
    execute "ALTER TABLE sal.quotegroup ADD PRIMARY KEY (quotegroup_id)"

    create_table "sal.quote_items", id: false do |t|
      t.decimal :item_id, precision: 38, scale: 0, null: false
      t.decimal :turn_around_time, precision: 38, scale: 0
      t.decimal :quote_price, null: false
      t.decimal :no_of_duplicates, precision: 38, scale: 0
      t.decimal :expected_no_of_samples, precision: 38, scale: 0
      t.string :quoteitem_comment, limit: 240
      t.decimal :expired, precision: 38, scale: 0, null: false
      t.decimal :attempt_attempt_id, precision: 38, scale: 0, null: false
      t.decimal :discount_rate
      t.decimal :suite_suite_id, precision: 38, scale: 0
      t.string :associated_text, limit: 240
      t.decimal :position, precision: 38, scale: 0
      t.decimal :testnname_test_and_name_id, precision: 38, scale: 0
      t.decimal :price_level_2_ticked, precision: 38, scale: 0
      t.decimal :price_level_2_break, precision: 38, scale: 0
      t.decimal :price_level_2_price
      t.decimal :price_level_3_ticked, precision: 38, scale: 0
      t.decimal :price_level_3_break, precision: 38, scale: 0
      t.decimal :price_level_3_price
      t.decimal :price_level_4_price
      t.decimal :price_level_4_ticked, precision: 38, scale: 0
      t.decimal :price_level_4_break, precision: 38, scale: 0
      t.decimal :trigger_level, precision: 38, scale: 0
      t.decimal :product_product_id
      t.decimal :quotegroup_quotegroup_id
      t.decimal :hidden, null: false
      t.decimal :subcontracted
      t.decimal :quote_price_old
      t.decimal :quote_price_by
      t.datetime :quote_price_updated, precision: 0
      t.decimal :quote_price_old2
      t.decimal :quote_price_bkup
      t.decimal :quote_price_by_2026
      t.decimal :quote_price_by_2026_new
      t.decimal :quote_price_2026_old
      t.decimal :quote_price_2026_new
      t.string :update_2026_nov_flag, limit: 1
    end
    execute "ALTER TABLE sal.quote_items ADD PRIMARY KEY (item_id)"

    create_table "sal.pricebreak", id: false do |t|
      t.decimal :pricebreak_id, null: false
      t.decimal :quotegroup_quotegroup_id, null: false
      t.decimal :expired, null: false
      t.decimal :breaklevel, null: false
      t.decimal :rate, null: false
    end
    execute "ALTER TABLE sal.pricebreak ADD PRIMARY KEY (pricebreak_id)"

    create_table "sal.standard_turn_arounds", id: false do |t|
      t.decimal :std_turn_id, precision: 38, scale: 0, null: false
      t.decimal :turnaround_days, precision: 38, scale: 0, null: false
      t.decimal :surcharge, null: false
      t.decimal :cmpny_company_id, precision: 38, scale: 0
      t.datetime :date_created, precision: 0, null: false
      t.string :who_created, limit: 240, null: false
      t.decimal :expired, precision: 38, scale: 0, null: false
      t.decimal :default_turnaround, precision: 38, scale: 0, null: false
    end
    execute "ALTER TABLE sal.standard_turn_arounds ADD PRIMARY KEY (std_turn_id)"

    create_table "sal.turn_around", id: false do |t|
      t.decimal :stdturn_std_turn_id, precision: 38, scale: 0, null: false
      t.decimal :turn_id, precision: 38, scale: 0, null: false
      t.decimal :expired, precision: 38, scale: 0, null: false
      t.decimal :attempt_attempt_id, precision: 38, scale: 0, null: false
    end
    execute "ALTER TABLE sal.turn_around ADD PRIMARY KEY (turn_id)"

    add_foreign_key "sal.quotes", "sal.attempts", column: :current_attempt, primary_key: :attempt_id, name: "quote_attempt_fk", deferrable: :deferred
    add_foreign_key "sal.attempts", "sal.quotes", column: :quote_quote_id, primary_key: :quote_id, name: "attempt_quote_fk"
    add_foreign_key "sal.quotegroup", "sal.attempts", column: :attempt_attempt_id, primary_key: :attempt_id, name: "sys_c0028124"
    add_foreign_key "sal.quotegroup", "sal.matrix", column: :matrix_matrix_id, primary_key: :matrix_id, name: "sys_c0028123"
    add_foreign_key "sal.quotegroup", "sal.quotegroup", column: :parent_quotegroup, primary_key: :quotegroup_id, name: "sys_c0028125"
    add_foreign_key "sal.quote_items", "sal.attempts", column: :attempt_attempt_id, primary_key: :attempt_id, name: "quoteitem_attempt_fk"
    add_foreign_key "sal.quote_items", "sal.quotegroup", column: :quotegroup_quotegroup_id, primary_key: :quotegroup_id, name: "sys_c0027577"
    add_foreign_key "sal.quote_items", "sal.tests_and_names", column: :testnname_test_and_name_id, primary_key: :test_and_name_id, name: "quoteitem_testnname_fk"
    add_foreign_key "sal.pricebreak", "sal.quotegroup", column: :quotegroup_quotegroup_id, primary_key: :quotegroup_id, name: "sys_c0028126"
    add_foreign_key "sal.turn_around", "sal.attempts", column: :attempt_attempt_id, primary_key: :attempt_id, name: "turnaround_attempt_fk"
    add_foreign_key "sal.turn_around", "sal.standard_turn_arounds", column: :stdturn_std_turn_id, primary_key: :std_turn_id, name: "turnaround_stdturn_fk"

    if Rails.env.development?
      execute "GRANT SELECT ON sal.quotes, sal.attempts, sal.quotegroup, sal.quote_items, sal.pricebreak, sal.standard_turn_arounds, sal.turn_around TO sgs_quote_pilot_reader"
    end
  end

  def down
    remove_foreign_key "sal.quotes", name: "quote_attempt_fk"
    drop_table "sal.turn_around"
    drop_table "sal.standard_turn_arounds"
    drop_table "sal.pricebreak"
    drop_table "sal.quote_items"
    drop_table "sal.quotegroup"
    drop_table "sal.attempts"
    drop_table "sal.quotes"
  end
end
