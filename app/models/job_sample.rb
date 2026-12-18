# == Schema Information
#
# Table name: job_samples
#
#  id                 :bigint           not null, primary key
#  condition          :string
#  customer_reference :string
#  depth              :string
#  location           :string
#  matrix_name        :string
#  on_hold            :integer
#  sample_number      :string
#  job_snapshot_id    :bigint           not null, indexed, uniquely indexed => [source_sample_id]
#  source_sample_id   :bigint           not null, uniquely indexed => [job_snapshot_id]
#
# Indexes
#
#  index_job_samples_on_job_snapshot_id                       (job_snapshot_id)
#  index_job_samples_on_job_snapshot_id_and_source_sample_id  (job_snapshot_id,source_sample_id) UNIQUE
#
# Foreign Keys
#
#  fk_rails_...  (job_snapshot_id => job_snapshots.id)
#
class JobSample < ApplicationRecord
  belongs_to :job_snapshot
  belongs_to :source_sample, class_name: "Sal::Sample", foreign_key: "source_sample_id", optional: true
  has_many :job_sample_tests, dependent: :delete_all

  def number
    (source_sample&.sample_number || sample_number).to_f.to_i
  end

  def label
    format("%03d", number)
  end

  def source_details
    source_sample || self
  end
end
