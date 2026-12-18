class AddAnalysisAccreditation < ActiveRecord::Migration[8.1]
  def change
    add_column :quote_snapshots, :accreditation_imported, :boolean, null: false, default: false
    add_column :job_snapshots, :accreditation_imported, :boolean, null: false, default: false

    [ :quote_items, :job_sample_tests, :job_analysis_components ].each do |table|
      change_table table do |t|
        t.bigint :accreditation_id
        t.string :accreditation_reportcode
      end
    end
    add_column :quote_items, :accreditation, :string
    add_column :job_sample_tests, :accreditation, :string
    add_column :quote_items, :subcontract_type_id, :bigint
    add_column :quote_items, :subcontract_reportcode, :string
  end
end
