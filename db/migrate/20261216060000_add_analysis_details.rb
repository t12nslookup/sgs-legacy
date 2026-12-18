class AddAnalysisDetails < ActiveRecord::Migration[8.1]
  def change
    add_column :quote_snapshots, :analysis_details_imported, :boolean, null: false, default: false
    add_column :job_snapshots, :analysis_details_imported, :boolean, null: false, default: false
    add_column :job_sample_tests, :suite_id, :bigint
    add_column :job_sample_tests, :group_placeholder, :boolean, null: false, default: false

    create_table :job_analysis_components do |t|
      t.references :job_snapshot, null: false, foreign_key: true
      t.bigint :quote_item_id, null: false
      t.bigint :component_quote_item_id
      t.string :analysis
      t.string :technique
      t.string :accreditation
    end

    [ :quote_items, :job_sample_tests, :job_analysis_components ].each do |table|
      change_table table do |t|
        t.bigint :test_definition_id
        t.bigint :test_and_name_id
        t.bigint :test_name_id
        t.decimal :lod_override
        t.decimal :default_lod
        t.decimal :lod
        t.bigint :units_top_override_id
        t.bigint :units_top_default_id
        t.bigint :units_bottom_override_id
        t.bigint :units_bottom_default_id
        t.bigint :units_top_id
        t.bigint :units_bottom_id
        t.string :units_top_name
        t.string :units_bottom_name
        t.integer :significant_figures
        t.integer :maximum_decimal_places
      end
    end
  end
end
