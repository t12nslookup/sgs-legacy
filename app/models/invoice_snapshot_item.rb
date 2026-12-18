# == Schema Information
#
# Table name: invoice_snapshot_items
#
#  id                  :bigint           not null, primary key
#  description         :string
#  matrix_name         :string
#  quantity            :decimal(, )
#  technique           :string
#  value               :decimal(, )
#  invoice_snapshot_id :bigint           not null, indexed
#
# Indexes
#
#  index_invoice_snapshot_items_on_invoice_snapshot_id  (invoice_snapshot_id)
#
# Foreign Keys
#
#  fk_rails_...  (invoice_snapshot_id => invoice_snapshots.id)
#
class InvoiceSnapshotItem < ApplicationRecord
  include InvoiceLineAmounts

  belongs_to :invoice_snapshot
end
