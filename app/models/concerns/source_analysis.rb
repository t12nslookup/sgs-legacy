module SourceAnalysis
  extend ActiveSupport::Concern

  PRELOAD = {
    source_test_and_name: [
      :reporting_unit_top, :reporting_unit_bottom,
      { test_definition: [ :lod_unit_top, :lod_unit_bottom, :accreditation ] }
    ]
  }.freeze

  included do
    belongs_to :source_test_and_name, class_name: "Sal::TestAndName",
               foreign_key: "test_and_name_id", optional: true
  end

  def analysis_definition
    source_test_and_name || self
  end
end
