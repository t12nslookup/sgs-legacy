class CreateSalInvoiceDetailTables < ActiveRecord::Migration[8.1]
  TABLES = %w[invoice_types currencies invoice_delivery].freeze

  def up
    int = { precision: 38, scale: 0 }

    create_table "sal.invoice_types", primary_key: "invoice_type_id", id: :decimal do |t|
      t.string :name, limit: 240, null: false
    end

    create_table "sal.currencies", primary_key: "currency_id", id: { type: :decimal, **int } do |t|
      t.string :currency_name, limit: 240, null: false
      t.string :currency_string, limit: 240, null: false
      t.decimal :buy_exchange_rate, null: false
      t.decimal :sell_exchange_rate
      t.decimal :minimum_commission
      t.decimal :break_value_1
      t.decimal :buy_break_rate_1
      t.decimal :sell_break_rate_1
      t.decimal :break_value_2
      t.decimal :buy_break_rate_2
      t.decimal :sell_break_rate_2
      t.decimal :break_value_3
      t.decimal :buy_break_rate_3
      t.decimal :sell_break_rate_3
    end

    create_table "sal.invoice_delivery", primary_key: "delivery_id", id: :decimal do |t|
      t.decimal :invoice_invoice_id, **int, null: false
      t.decimal :method_method_id, null: false
      t.string :who_requested, limit: 80
      t.datetime :when_requested, precision: 0, null: false
      t.datetime :when_delivered, precision: 0
      t.decimal :cancelled, null: false
      t.decimal :job_job_id, **int
      t.string :email_address, limit: 240
    end

    execute "GRANT SELECT ON #{TABLES.map { |t| "sal.#{t}" }.join(', ')} TO sgs_quote_pilot_reader" if Rails.env.development?
  end

  def down
    TABLES.each { |table| drop_table "sal.#{table}" }
  end
end
