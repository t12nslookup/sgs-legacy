class AddJobCurrency < ActiveRecord::Migration[8.1]
  def change
    add_column :job_snapshots, :currency_string, :string
  end
end
