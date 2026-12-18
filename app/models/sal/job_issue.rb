# == Schema Information
#
# Table name: sal.jobissue
#
#  analysis_due               :datetime
#  current_state              :decimal(38, )
#  customer_purchase_order    :string(240)
#  customer_reference         :string(240)
#  date_logged_in             :datetime         not null
#  expected_premium           :decimal(, )
#  expected_value             :decimal(, )
#  inspected_by               :string(240)      not null
#  invoiced                   :decimal(38, )
#  invoiced_premium           :decimal(, )
#  invoiced_value             :decimal(, )
#  issue_number               :decimal(, )      not null
#  logged_in_by               :string(240)      not null
#  notes                      :string(1000)
#  number_of_samples_expected :decimal(, )      not null
#  project_site               :string(240)
#  reason_for_modifications   :string(240)
#  report_due                 :datetime         not null
#  turn_around_time           :decimal(, )
#  cntct_contact_id           :decimal(38, )
#  com_branch_id              :decimal(38, )    not null
#  job_job_id                 :decimal(38, )    not null, indexed
#  jobissue_id                :decimal(38, )    not null, primary key
#  jsn_state_id               :decimal(38, )
#  project_id                 :string(240)
#
# Indexes
#
#  archive_jobissue_job  (job_job_id)
#
# Foreign Keys
#
#  jobissue_job_fk  (job_job_id => jobs.job_id)
#
module Sal
  class JobIssue < SourceRecord
    self.table_name = "sal.jobissue"
    self.primary_key = "jobissue_id"

    belongs_to :job, class_name: "Sal::Job", foreign_key: "job_job_id", inverse_of: :issues
    has_many :sample_issues, class_name: "Sal::SampleIssue", foreign_key: "jobissue_jobissue_id", inverse_of: :job_issue
  end
end
