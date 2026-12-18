class CreateSalAttemptLabels < ActiveRecord::Migration[8.1]
  def change
    create_table "sal.attempt_labels", primary_key: "attempt_id", id: { type: :decimal, precision: 38, scale: 0 } do |t|
      t.decimal :quote_quote_id, precision: 38, scale: 0, null: false
      t.decimal :issue_number, precision: 38, scale: 0
    end

    reversible do |direction|
      direction.up do
        execute "GRANT SELECT ON sal.attempt_labels TO sgs_quote_pilot_reader" if Rails.env.development?
      end
    end
  end
end
