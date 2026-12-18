# == Schema Information
#
# Table name: job_snapshots
#
#  id                        :bigint           not null, primary key
#  accreditation_imported    :boolean          default(FALSE), not null
#  analysis_details_imported :boolean          default(FALSE), not null
#  analysis_due              :datetime
#  client_company            :string
#  client_contact            :string
#  currency_string           :string
#  customer_purchase_order   :string
#  customer_reference        :string
#  date_logged_in            :datetime
#  expected_premium          :decimal(, )
#  expected_value            :decimal(, )
#  extracted_at              :datetime         not null
#  issue_number              :integer
#  notes                     :text
#  project_site              :string
#  report_due                :datetime
#  customer_branch_id        :bigint
#  customer_id               :bigint           indexed
#  job_id                    :bigint           not null
#  quote_id                  :bigint
#
# Indexes
#
#  index_job_snapshots_on_customer_id  (customer_id)
#
# Foreign Keys
#
#  fk_rails_...  (customer_id => archive_customers.company_id)
#
class JobSnapshot < ApplicationRecord
  has_one :source_issue, class_name: "Sal::JobIssue", foreign_key: "jobissue_id", primary_key: "id"
  has_many :job_samples, dependent: :destroy
  has_many :job_analysis_components, dependent: :destroy

  def reference
    "#{job_id}-#{issue_number}"
  end
end
