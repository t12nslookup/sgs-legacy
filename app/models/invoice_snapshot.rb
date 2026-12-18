# == Schema Information
#
# Table name: invoice_snapshots
#
#  id                 :bigint           not null, primary key
#  client_company     :string
#  client_contact     :string
#  currency_string    :string
#  extracted_at       :datetime         not null
#  invoice_number     :string
#  invoice_postfix    :string
#  invoice_prefix     :string
#  invoice_type       :integer
#  invoiced_premium   :decimal(, )
#  invoiced_value     :decimal(, )
#  minimum_charge     :decimal(, )
#  vat_rate           :decimal(, )
#  when_invoiced      :datetime
#  customer_branch_id :bigint
#  customer_id        :bigint           indexed
#
# Indexes
#
#  index_invoice_snapshots_on_customer_id  (customer_id)
#
# Foreign Keys
#
#  fk_rails_...  (customer_id => archive_customers.company_id)
#
class InvoiceSnapshot < ApplicationRecord
  has_one :source_invoice, class_name: "Sal::Invoice", foreign_key: "invoice_id", primary_key: "id"
  has_many :invoice_snapshot_items, dependent: :delete_all
  has_many :invoice_snapshot_jobs, dependent: :delete_all

  def reference
    [ invoice_prefix, invoice_number, invoice_postfix ].filter_map do |part|
      part.to_s.gsub(/\A[ -]+|[ -]+\z/, "").presence
    end.join("-")
  end
end
