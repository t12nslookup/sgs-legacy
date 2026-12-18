# == Schema Information
#
# Table name: sal.jobs
#
#  current_issue       :decimal(, )
#  dispatch_invoice_to :decimal(38, )
#  dispatch_report_to  :decimal(38, )
#  duration_offset     :decimal(, )
#  invoice_to          :decimal(38, )
#  priority            :decimal(, )
#  report_to           :decimal(38, )
#  job_id              :decimal(38, )    not null, primary key
#  job_job_id          :decimal(38, )    uniquely indexed
#  quote_quote_id      :decimal(38, )    not null
#  salesman_id         :decimal(38, )
#
# Indexes
#
#  job_job_uk  (job_job_id) UNIQUE
#
# Foreign Keys
#
#  job_quote_fk  (quote_quote_id => quotes.quote_id)
#  sys_c0027535  (current_issue => jobissue.jobissue_id) DEFERRABLE INITIALLY DEFERRED
#
module Sal
  class Job < SourceRecord
    self.table_name = "sal.jobs"
    self.primary_key = "job_id"

    belongs_to :quote, class_name: "Sal::Quote", foreign_key: "quote_quote_id"
    belongs_to :current_issue_record, class_name: "Sal::JobIssue", foreign_key: "current_issue", optional: true
    has_many :issues, class_name: "Sal::JobIssue", foreign_key: "job_job_id", inverse_of: :job
  end
end
