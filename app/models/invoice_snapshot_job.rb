# == Schema Information
#
# Table name: invoice_snapshot_jobs
#
#  id                  :bigint           not null, primary key
#  issue_number        :integer
#  invoice_snapshot_id :bigint           not null, indexed
#  job_id              :bigint           not null
#  jobissue_id         :bigint           not null
#
# Indexes
#
#  index_invoice_snapshot_jobs_on_invoice_snapshot_id  (invoice_snapshot_id)
#
# Foreign Keys
#
#  fk_rails_...  (invoice_snapshot_id => invoice_snapshots.id)
#
class InvoiceSnapshotJob < ApplicationRecord
  belongs_to :invoice_snapshot
end
