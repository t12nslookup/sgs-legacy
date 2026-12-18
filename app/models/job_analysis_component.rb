# == Schema Information
#
# Table name: job_analysis_components
#
#  id                       :bigint           not null, primary key
#  accreditation            :string
#  accreditation_reportcode :string
#  analysis                 :string
#  default_lod              :decimal(, )
#  lod                      :decimal(, )
#  lod_override             :decimal(, )
#  maximum_decimal_places   :integer
#  significant_figures      :integer
#  technique                :string
#  units_bottom_name        :string
#  units_top_name           :string
#  accreditation_id         :bigint
#  component_quote_item_id  :bigint
#  job_snapshot_id          :bigint           not null, indexed
#  quote_item_id            :bigint           not null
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
#  index_job_analysis_components_on_job_snapshot_id  (job_snapshot_id)
#
# Foreign Keys
#
#  fk_rails_...  (job_snapshot_id => job_snapshots.id)
#
class JobAnalysisComponent < ApplicationRecord
  include SourceAnalysis

  belongs_to :job_snapshot
end
