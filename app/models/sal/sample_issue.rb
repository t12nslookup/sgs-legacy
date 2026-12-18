# == Schema Information
#
# Table name: sal.sample_issue
#
#  expired                   :decimal(38, )    not null
#  expired_date              :datetime
#  jobissue_jobissue_id      :decimal(38, )    not null, indexed
#  sample_issue_id           :decimal(38, )    not null, primary key
#  sample_sample_id          :decimal(38, )    not null, indexed
#  subcontrct_subcontract_id :decimal(38, )
#
# Indexes
#
#  archive_sample_issue_jobissue  (jobissue_jobissue_id)
#  archive_sample_issue_sample    (sample_sample_id)
#
# Foreign Keys
#
#  sampissue_jobissue_fk  (jobissue_jobissue_id => jobissue.jobissue_id)
#  sampissue_sample_fk    (sample_sample_id => samples.sample_id)
#
module Sal
  class SampleIssue < SourceRecord
    self.table_name = "sal.sample_issue"
    self.primary_key = "sample_issue_id"

    belongs_to :job_issue, class_name: "Sal::JobIssue", foreign_key: "jobissue_jobissue_id", inverse_of: :sample_issues
    belongs_to :sample, class_name: "Sal::Sample", foreign_key: "sample_sample_id", inverse_of: :sample_issues
  end
end
