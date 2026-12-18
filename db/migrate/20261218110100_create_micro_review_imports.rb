class CreateMicroReviewImports < ActiveRecord::Migration[8.1]
  def up
    create_table "public.micro_review_imports", primary_key: :job_id,
                 id: { type: :decimal, precision: 38, scale: 0 } do |t|
      t.datetime :extracted_at, null: false
    end
    add_foreign_key "public.micro_review_imports", "sal.jobs", column: :job_id, primary_key: :job_id
    execute "GRANT SELECT ON public.micro_review_imports TO sgs_quote_pilot_reader" if Rails.env.development?
  end

  def down
    drop_table "public.micro_review_imports"
  end
end
