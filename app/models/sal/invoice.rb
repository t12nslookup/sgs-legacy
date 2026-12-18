# == Schema Information
#
# Table name: sal.invoices
#
#  actioner                :string(240)      not null
#  invoice_number          :decimal(, )
#  invoice_postfix         :string(6)
#  invoice_prefix          :string(6)
#  invoice_query_number    :decimal(, )
#  invoicecontact          :decimal(, )
#  invoiced_premium        :decimal(, )      not null
#  invoiced_value          :decimal(, )      not null
#  last_seen               :datetime
#  minimum_adjustment      :decimal(, )
#  minimum_charge          :decimal(, )
#  minimum_sample          :decimal(, )
#  send_invoice_to         :decimal(38, )
#  showsamples             :decimal(, )
#  vat_rate                :decimal(, )
#  wave_premium            :decimal(, )
#  when_invoiced           :datetime         not null
#  working_days            :decimal(, )
#  cntct_contact_id        :decimal(38, )
#  display_currency_id     :decimal(38, )
#  invoice_currency_id     :decimal(38, )
#  invoice_id              :decimal(38, )    not null, primary key
#  invoice_invoice_id      :decimal(38, )
#  invtype_invoice_type_id :decimal(, )
#  jsn_state_id            :decimal(38, )    not null
#
# Foreign Keys
#
#  invoice_invoice_fk  (invoice_invoice_id => invoices.invoice_id)
#
module Sal
  class Invoice < SourceRecord
    self.table_name = "sal.invoices"
    self.primary_key = "invoice_id"

    belongs_to :parent_invoice, class_name: "Sal::Invoice", foreign_key: "invoice_invoice_id", optional: true
    has_many :invoice_items, class_name: "Sal::InvoiceItem", foreign_key: "invoice_invoice_id", inverse_of: :invoice
    has_many :invoice_job_links, class_name: "Sal::InvoiceToJob", foreign_key: "invoice_invoice_id", inverse_of: :invoice

    alias_attribute :invoice_type, :invtype_invoice_type_id
  end
end
