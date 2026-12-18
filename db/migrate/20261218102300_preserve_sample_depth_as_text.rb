class PreserveSampleDepthAsText < ActiveRecord::Migration[8.1]
  def up
    change_column :job_samples, :depth, :string
  end

  def down
    raise ActiveRecord::IrreversibleMigration, "Sample depth may contain non-numeric text"
  end
end
