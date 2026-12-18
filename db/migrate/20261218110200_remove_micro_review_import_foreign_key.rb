class RemoveMicroReviewImportForeignKey < ActiveRecord::Migration[8.1]
  def up
    remove_foreign_key "public.micro_review_imports", name: "fk_rails_a152a2f2b7"
  end

  def down
    add_foreign_key "public.micro_review_imports", "sal.jobs", column: :job_id,
                    primary_key: :job_id, name: "fk_rails_a152a2f2b7"
  end
end
