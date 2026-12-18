class CreateCustomerTriggerImports < ActiveRecord::Migration[8.1]
  def up
    create_table "public.customer_trigger_imports", primary_key: :company_id,
                 id: { type: :decimal, precision: 38, scale: 0 } do |t|
      t.datetime :extracted_at, null: false
    end
    execute "GRANT SELECT ON public.customer_trigger_imports TO sgs_quote_pilot_reader" if Rails.env.development?
  end

  def down
    drop_table "public.customer_trigger_imports"
  end
end
