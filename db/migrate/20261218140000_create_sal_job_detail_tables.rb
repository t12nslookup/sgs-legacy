class CreateSalJobDetailTables < ActiveRecord::Migration[8.1]
  TABLES = %w[people job_state_names job_state jobissue_to_correspondence sample_to_correspondence
              sample_storage credit_check_status].freeze

  def up
    int = { precision: 38, scale: 0 }

    create_table "sal.people", primary_key: "person_id", id: { type: :decimal, **int } do |t|
      t.string :title, limit: 10
      t.string :firstname, limit: 240
      t.string :middlename, limit: 240
      t.string :surname, limit: 240, null: false
      t.string :height, limit: 240
      t.string :weight, limit: 240
      t.decimal :shoe_size
      t.string :mothers_maiden_name, limit: 240
      t.string :person_type, limit: 10, null: false
      t.decimal :expired, **int, null: false
      t.string :createdby, limit: 240, null: false
      t.string :name_string, limit: 240, null: false
      t.string :username, limit: 240
    end

    create_table "sal.job_state_names", primary_key: "state_id", id: { type: :decimal, **int } do |t|
      t.string :state_name, limit: 240, null: false
      t.string :state_definition, limit: 1000
      t.string :state_group, limit: 240, null: false
      t.string :creator, limit: 240, null: false
      t.datetime :when_created, precision: 0, null: false
      t.string :accessible_by, limit: 240
      t.decimal :expired, **int, null: false
      t.decimal :state_group_order, **int
    end

    create_table "sal.job_state", id: false do |t|
      t.string :reason_for_change, limit: 240
      t.decimal :state_id, **int, null: false
      t.decimal :current_state, **int, null: false
      t.datetime :date_of_change, precision: 0, null: false
      t.string :who_changed_it, limit: 240, null: false
      t.decimal :jobissue_jobissue_id, **int
      t.decimal :expired, **int, null: false
      t.decimal :cntct_contact_id, **int
    end
    execute "ALTER TABLE sal.job_state ADD PRIMARY KEY (state_id)"
    add_index "sal.job_state", :jobissue_jobissue_id

    create_table "sal.jobissue_to_correspondence", id: false do |t|
      t.decimal :j2c_id, null: false
      t.decimal :correspondence_id, null: false
      t.decimal :jobissue_jobissue_id, **int, null: false
      t.datetime :expired, precision: 0
    end
    execute "ALTER TABLE sal.jobissue_to_correspondence ADD PRIMARY KEY (j2c_id)"
    add_index "sal.jobissue_to_correspondence", :jobissue_jobissue_id

    create_table "sal.sample_to_correspondence", id: false do |t|
      t.decimal :s2c_id, null: false
      t.decimal :correspondence_id, null: false
      t.decimal :sample_sample_id, **int, null: false
      t.datetime :expired, precision: 0
    end
    execute "ALTER TABLE sal.sample_to_correspondence ADD PRIMARY KEY (s2c_id)"
    add_index "sal.sample_to_correspondence", :sample_sample_id

    create_table "sal.sample_storage", primary_key: "storage_id", id: { type: :decimal, **int } do |t|
      t.string :storage_text, limit: 240, null: false
      t.string :actioner, limit: 240, null: false
      t.datetime :when_created, precision: 0, null: false
      t.decimal :expired, **int, null: false
    end

    create_table "sal.credit_check_status", primary_key: "credit_check_status_id", id: :decimal do |t|
      t.string :credit_check_status, limit: 200, null: false
      t.decimal :expired
      t.decimal :credit_warn
      t.decimal :stop_job
    end

    execute "GRANT SELECT ON #{TABLES.map { |t| "sal.#{t}" }.join(', ')} TO sgs_quote_pilot_reader" if Rails.env.development?
  end

  def down
    TABLES.each { |table| drop_table "sal.#{table}" }
  end
end
