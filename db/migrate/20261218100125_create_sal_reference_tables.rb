class CreateSalReferenceTables < ActiveRecord::Migration[8.1]
  def up
    create_schema :sal
    create_table "sal.accreditation", id: false do |t|
      t.decimal :accreditation_id, precision: 38, scale: 0, null: false
      t.string :accreditation_name, limit: 240, null: false
      t.string :image_url, limit: 240
      t.decimal :expired, precision: 38, scale: 0, null: false
      t.string :description, limit: 240, null: false
      t.string :reportcode, limit: 10, null: false
      t.decimal :detailed_subcontracting
    end
    execute "ALTER TABLE sal.accreditation ADD PRIMARY KEY (accreditation_id)"
    create_table "sal.matrix", id: false do |t|
      t.decimal :matrix_id, precision: 38, scale: 0, null: false
      t.string :matrix_name, limit: 240, null: false
      t.decimal :sample_density
      t.decimal :expired, precision: 38, scale: 0, null: false
      t.string :actioner, limit: 240, null: false
      t.datetime :when_created, precision: 0, null: false
      t.string :dataloadname, limit: 9
      t.decimal :requires_date_sampled
    end
    execute "ALTER TABLE sal.matrix ADD PRIMARY KEY (matrix_id)"
    create_table "sal.techniques", id: false do |t|
      t.decimal :techniqueid, precision: 38, scale: 0, null: false
      t.string :technique_name, limit: 240, null: false
      t.string :short_technique_name, limit: 240, null: false
      t.decimal :expired, precision: 38, scale: 0, null: false
      t.string :who_created, limit: 240, null: false
      t.datetime :when_created, precision: 0, null: false
      t.string :prefix, limit: 240
      t.string :postfix, limit: 240
      t.decimal :sort_order, precision: 38, scale: 0
      t.string :default_dataloadname, limit: 5
      t.decimal :subcontracted_to, precision: 3, scale: 0
      t.decimal :plate_weight
    end
    execute "ALTER TABLE sal.techniques ADD PRIMARY KEY (techniqueid)"
    create_table "sal.testnames", id: false do |t|
      t.decimal :testname_id, precision: 38, scale: 0, null: false
      t.string :short_test_name, limit: 240, null: false
      t.decimal :expired, precision: 38, scale: 0, null: false
      t.string :full_test_name, limit: 240, null: false
      t.string :phonetic_name, limit: 240, null: false
      t.string :personnel, limit: 240, null: false
      t.datetime :testname_date, precision: 0, null: false
      t.decimal :preferred, precision: 38, scale: 0, null: false
      t.string :acronym_name, limit: 240
      t.decimal :cas_number_1, precision: 38, scale: 0
      t.decimal :cas_number_2, precision: 38, scale: 0
      t.decimal :cas_number_3, precision: 38, scale: 0
      t.decimal :testnaming_naming_id, precision: 38, scale: 0
      t.decimal :test_type_test_type_id, precision: 38, scale: 0
      t.decimal :extraction_extraction_id, precision: 38, scale: 0
      t.decimal :molecular_weight
      t.decimal :cas_sum, precision: 38, scale: 0
    end
    execute "ALTER TABLE sal.testnames ADD PRIMARY KEY (testname_id)"
    create_table "sal.tests", id: false do |t|
      t.decimal :test_id, precision: 38, scale: 0, null: false
      t.decimal :individual_analysis_time, precision: 38, scale: 0
      t.decimal :report_preparation_time, precision: 38, scale: 0
      t.decimal :default_lod_units_bottom, precision: 38, scale: 0
      t.decimal :default_lod_units_top, precision: 38, scale: 0
      t.decimal :default_reporting_units_top, precision: 38, scale: 0
      t.decimal :uncertainty_units_bottom, precision: 38, scale: 0
      t.decimal :uncertainty_units_top, precision: 38, scale: 0
      t.decimal :uncertainty_calculation, precision: 38, scale: 0
      t.string :method_summary_link, limit: 240
      t.decimal :expired, precision: 38, scale: 0, null: false
      t.decimal :parallel_processing_time, precision: 38, scale: 0
      t.decimal :default_lod
      t.decimal :default_reporting_units_bottom, precision: 38, scale: 0
      t.decimal :uncertainty
      t.decimal :lod_is_changeable, precision: 38, scale: 0
      t.string :sop_link, limit: 240
      t.decimal :max_detection
      t.decimal :glp, precision: 38, scale: 0
      t.decimal :price_priceid, precision: 38, scale: 0
      t.decimal :matrix_matrix_id, precision: 38, scale: 0, null: false
      t.decimal :accredited_accreditation_id, precision: 38, scale: 0, null: false
      t.decimal :technique_techniqueid, precision: 38, scale: 0, null: false
      t.decimal :suite_suite_id, precision: 38, scale: 0
      t.decimal :current_state, precision: 38, scale: 0
      t.string :actioner, limit: 240
      t.datetime :when_created, precision: 0
      t.decimal :significant_figures, precision: 38, scale: 0
      t.decimal :maximum_decimal_places, precision: 38, scale: 0
      t.decimal :extraction_extraction_id, precision: 38, scale: 0
      t.decimal :for_validation, null: false
      t.decimal :old_accred_accred_id
      t.decimal :old_tech_id
    end
    execute "ALTER TABLE sal.tests ADD PRIMARY KEY (test_id)"
    create_table "sal.tests_and_names", id: false do |t|
      t.decimal :test_and_name_id, precision: 38, scale: 0, null: false
      t.decimal :expired, precision: 38, scale: 0, null: false
      t.decimal :test_test_id, precision: 38, scale: 0, null: false
      t.decimal :testname_testname_id, precision: 38, scale: 0, null: false
      t.decimal :limit_of_reporting
      t.decimal :reporting_units_top, precision: 38, scale: 0
      t.decimal :reporting_units_bottom, precision: 38, scale: 0
      t.decimal :stock_stock_code, precision: 38, scale: 0
    end
    execute "ALTER TABLE sal.tests_and_names ADD PRIMARY KEY (test_and_name_id)"
    create_table "sal.trivial_matrix", id: false do |t|
      t.decimal :trivial_id, precision: 38, scale: 0, null: false
      t.string :trivial_name, limit: 240, null: false
      t.string :creator, limit: 240, null: false
      t.datetime :when_created, precision: 0, null: false
      t.decimal :expired, precision: 38, scale: 0, null: false
      t.decimal :matrix_matrix_id, precision: 38, scale: 0, null: false
      t.decimal :regulatory_trivial, null: false
    end
    execute "ALTER TABLE sal.trivial_matrix ADD PRIMARY KEY (trivial_id)"
    create_table "sal.units", id: false do |t|
      t.decimal :units_id, precision: 38, scale: 0, null: false
      t.string :name, limit: 240, null: false
      t.decimal :multiplier, null: false
      t.string :textname, limit: 240
      t.decimal :base_unit_id
    end
    execute "ALTER TABLE sal.units ADD PRIMARY KEY (units_id)"
    add_foreign_key "sal.tests", "sal.accreditation", column: :accredited_accreditation_id, primary_key: :accreditation_id, name: "test_accredited_fk"
    add_foreign_key "sal.tests", "sal.matrix", column: :matrix_matrix_id, primary_key: :matrix_id, name: "test_matrix_fk"
    add_foreign_key "sal.tests", "sal.techniques", column: :technique_techniqueid, primary_key: :techniqueid, name: "test_technique_fk"
    add_foreign_key "sal.tests", "sal.units", column: :default_reporting_units_top, primary_key: :units_id, name: "test_units_fk"
    add_foreign_key "sal.tests", "sal.units", column: :default_reporting_units_bottom, primary_key: :units_id, name: "test_units_fk2"
    add_foreign_key "sal.tests", "sal.units", column: :default_lod_units_top, primary_key: :units_id, name: "test_units_fk3"
    add_foreign_key "sal.tests", "sal.units", column: :default_lod_units_bottom, primary_key: :units_id, name: "test_units_fk4"
    add_foreign_key "sal.tests", "sal.units", column: :uncertainty_units_top, primary_key: :units_id, name: "test_units_fk5"
    add_foreign_key "sal.tests", "sal.units", column: :uncertainty_units_bottom, primary_key: :units_id, name: "test_units_fk6"
    add_foreign_key "sal.tests_and_names", "sal.testnames", column: :testname_testname_id, primary_key: :testname_id, name: "testnname_testname_fk"
    add_foreign_key "sal.tests_and_names", "sal.tests", column: :test_test_id, primary_key: :test_id, name: "testnname_test_fk"
    add_foreign_key "sal.tests_and_names", "sal.units", column: :reporting_units_top, primary_key: :units_id, name: "testnname_units_fk"
    add_foreign_key "sal.tests_and_names", "sal.units", column: :reporting_units_bottom, primary_key: :units_id, name: "testnname_units_fk2"
    add_foreign_key "sal.trivial_matrix", "sal.matrix", column: :matrix_matrix_id, primary_key: :matrix_id, name: "trivialmat_matrix_fk"
    if Rails.env.development?
      execute "GRANT USAGE ON SCHEMA sal TO sgs_quote_pilot_reader"
      execute "GRANT SELECT ON ALL TABLES IN SCHEMA sal TO sgs_quote_pilot_reader"
    end
  end

  def down
    remove_foreign_key "sal.trivial_matrix", name: "trivialmat_matrix_fk"
    remove_foreign_key "sal.tests_and_names", name: "testnname_units_fk2"
    remove_foreign_key "sal.tests_and_names", name: "testnname_units_fk"
    remove_foreign_key "sal.tests_and_names", name: "testnname_test_fk"
    remove_foreign_key "sal.tests_and_names", name: "testnname_testname_fk"
    remove_foreign_key "sal.tests", name: "test_units_fk6"
    remove_foreign_key "sal.tests", name: "test_units_fk5"
    remove_foreign_key "sal.tests", name: "test_units_fk4"
    remove_foreign_key "sal.tests", name: "test_units_fk3"
    remove_foreign_key "sal.tests", name: "test_units_fk2"
    remove_foreign_key "sal.tests", name: "test_units_fk"
    remove_foreign_key "sal.tests", name: "test_technique_fk"
    remove_foreign_key "sal.tests", name: "test_matrix_fk"
    remove_foreign_key "sal.tests", name: "test_accredited_fk"
    drop_table "sal.units"
    drop_table "sal.trivial_matrix"
    drop_table "sal.tests_and_names"
    drop_table "sal.tests"
    drop_table "sal.testnames"
    drop_table "sal.techniques"
    drop_table "sal.matrix"
    drop_table "sal.accreditation"
    drop_schema :sal
  end
end
