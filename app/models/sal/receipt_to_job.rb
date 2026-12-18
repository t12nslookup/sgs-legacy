# == Schema Information
#
# Table name: sal.receipts_to_jobs
#
#  expired            :decimal(38, )    not null
#  whenattached       :datetime         not null
#  whoattached        :string(240)      not null
#  cntct_contact_id   :decimal(38, )
#  job_job_id         :decimal(38, )    not null, indexed
#  receipt_to_job_id  :decimal(38, )    not null, primary key
#  receive_recieve_id :decimal(38, )    not null
#
# Indexes
#
#  archive_receipts_to_jobs_job  (job_job_id)
#
# Foreign Keys
#
#  receiptjob_job_fk      (job_job_id => jobs.job_id)
#  receiptjob_receive_fk  (receive_recieve_id => receipts.recieve_id)
#
module Sal
  class ReceiptToJob < SourceRecord
    self.table_name = "sal.receipts_to_jobs"
    self.primary_key = "receipt_to_job_id"

    belongs_to :receipt, class_name: "Sal::Receipt", foreign_key: "receive_recieve_id"
    belongs_to :job, class_name: "Sal::Job", foreign_key: "job_job_id"
  end
end
