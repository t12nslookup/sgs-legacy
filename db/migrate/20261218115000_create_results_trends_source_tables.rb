class CreateResultsTrendsSourceTables < ActiveRecord::Migration[8.1]
  def up
    create_table "sal.tests_on_aliquot_state_names", primary_key: :name_id,
                 id: { type: :decimal, precision: 38, scale: 0 } do |t|
      t.string :name, limit: 240, null: false
      t.string :personel, limit: 240
      t.decimal :expired, precision: 38, scale: 0
      t.datetime :created, precision: 0
      t.datetime :deleted, precision: 0
      t.string :short_name, limit: 30
      t.string :description, limit: 200
    end
    create_table "public.results_trends_imports", primary_key: :job_id,
                 id: { type: :decimal, precision: 38, scale: 0 } do |t|
      t.datetime :extracted_at, null: false
    end
    if Rails.env.development?
      execute "GRANT SELECT ON sal.tests_on_aliquot_state_names, public.results_trends_imports TO sgs_quote_pilot_reader"
    end
  end

  def down
    drop_table "public.results_trends_imports"
    drop_table "sal.tests_on_aliquot_state_names"
  end
end
