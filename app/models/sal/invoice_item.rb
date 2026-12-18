# == Schema Information
#
# Table name: sal.invoice_items
#
#  actioner                   :string(240)      not null
#  expired                    :decimal(38, )    not null
#  invitem_count              :decimal(, )      not null
#  value                      :decimal(, )      not null
#  when_created               :datetime         not null
#  invoice_invoice_id         :decimal(38, )    not null, indexed
#  invoice_item_id            :decimal(38, )    not null, primary key
#  quoteitem_item_id          :decimal(38, )
#  testnname_test_and_name_id :decimal(38, )    not null
#
# Indexes
#
#  archive_invoice_items_invoice  (invoice_invoice_id)
#
# Foreign Keys
#
#  invitem_invoice_fk    (invoice_invoice_id => invoices.invoice_id)
#  invitem_testnname_fk  (testnname_test_and_name_id => tests_and_names.test_and_name_id)
#  sys_c0027518          (quoteitem_item_id => sal.quote_items.item_id)
#
module Sal
  class InvoiceItem < SourceRecord
    include InvoiceLineAmounts

    self.table_name = "sal.invoice_items"
    self.primary_key = "invoice_item_id"

    belongs_to :invoice, class_name: "Sal::Invoice", foreign_key: "invoice_invoice_id", inverse_of: :invoice_items
    belongs_to :test_and_name, class_name: "Sal::TestAndName", foreign_key: "testnname_test_and_name_id"
    belongs_to :quote_item, class_name: "Sal::QuoteItem", foreign_key: "quoteitem_item_id", optional: true

    alias_attribute :quantity, :invitem_count
  end
end
