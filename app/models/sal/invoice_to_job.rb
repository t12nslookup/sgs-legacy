# == Schema Information
#
# Table name: sal.invoices_to_jobs
#
#  actioner             :string(240)      not null
#  associated_invoice   :decimal(38, )
#  combined             :decimal(38, )
#  expired              :decimal(38, )    not null
#  whencreated          :datetime         not null
#  invoice_invoice_id   :decimal(38, )    not null, indexed
#  invoice_to_job_id    :decimal(38, )    not null, primary key
#  jobissue_jobissue_id :decimal(38, )    not null, indexed
#
# Indexes
#
#  archive_invoices_to_jobs_invoice   (invoice_invoice_id)
#  archive_invoices_to_jobs_jobissue  (jobissue_jobissue_id)
#
# Foreign Keys
#
#  invtojob_invoice_fk   (invoice_invoice_id => invoices.invoice_id)
#  invtojob_invoice_fk2  (associated_invoice => invoices.invoice_id)
#  invtojob_jobissue_fk  (jobissue_jobissue_id => jobissue.jobissue_id)
#
module Sal
  class InvoiceToJob < SourceRecord
    self.table_name = "sal.invoices_to_jobs"
    self.primary_key = "invoice_to_job_id"

    belongs_to :invoice, class_name: "Sal::Invoice", foreign_key: "invoice_invoice_id", inverse_of: :invoice_job_links
    belongs_to :associated_invoice_record, class_name: "Sal::Invoice", foreign_key: "associated_invoice", optional: true
    belongs_to :job_issue, class_name: "Sal::JobIssue", foreign_key: "jobissue_jobissue_id"
  end
end
