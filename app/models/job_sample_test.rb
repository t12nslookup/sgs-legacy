# == Schema Information
#
# Table name: job_sample_tests
#
#  id                       :bigint           not null, primary key
#  accreditation            :string
#  accreditation_reportcode :string
#  analysis                 :string
#  default_lod              :decimal(, )
#  group_placeholder        :boolean          default(FALSE), not null
#  lod                      :decimal(, )
#  lod_override             :decimal(, )
#  matrix_name              :string
#  maximum_decimal_places   :integer
#  significant_figures      :integer
#  technique                :string
#  units_bottom_name        :string
#  units_top_name           :string
#  accreditation_id         :bigint
#  job_sample_id            :bigint           not null, indexed
#  quote_item_id            :bigint
#  source_test_id           :bigint           not null
#  suite_id                 :bigint
#  test_and_name_id         :bigint
#  test_definition_id       :bigint
#  test_name_id             :bigint
#  units_bottom_default_id  :bigint
#  units_bottom_id          :bigint
#  units_bottom_override_id :bigint
#  units_top_default_id     :bigint
#  units_top_id             :bigint
#  units_top_override_id    :bigint
#
# Indexes
#
#  index_job_sample_tests_on_job_sample_id  (job_sample_id)
#
# Foreign Keys
#
#  fk_rails_...  (job_sample_id => job_samples.id)
#
class JobSampleTest < ApplicationRecord
  include SourceAnalysis

  belongs_to :job_sample
end
