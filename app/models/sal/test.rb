# == Schema Information
#
# Table name: sal.tests
#
#  actioner                       :string(240)
#  current_state                  :decimal(38, )
#  default_lod                    :decimal(, )
#  default_lod_units_bottom       :decimal(38, )
#  default_lod_units_top          :decimal(38, )
#  default_reporting_units_bottom :decimal(38, )
#  default_reporting_units_top    :decimal(38, )
#  expired                        :decimal(38, )    not null
#  for_validation                 :decimal(, )      not null
#  glp                            :decimal(38, )
#  individual_analysis_time       :decimal(38, )
#  lod_is_changeable              :decimal(38, )
#  max_detection                  :decimal(, )
#  maximum_decimal_places         :decimal(38, )
#  method_summary_link            :string(240)
#  parallel_processing_time       :decimal(38, )
#  price_priceid                  :decimal(38, )
#  report_preparation_time        :decimal(38, )
#  significant_figures            :decimal(38, )
#  sop_link                       :string(240)
#  technique_techniqueid          :decimal(38, )    not null
#  uncertainty                    :decimal(, )
#  uncertainty_calculation        :decimal(38, )
#  uncertainty_units_bottom       :decimal(38, )
#  uncertainty_units_top          :decimal(38, )
#  when_created                   :datetime
#  accredited_accreditation_id    :decimal(38, )    not null
#  extraction_extraction_id       :decimal(38, )
#  matrix_matrix_id               :decimal(38, )    not null
#  old_accred_accred_id           :decimal(, )
#  old_tech_id                    :decimal(, )
#  suite_suite_id                 :decimal(38, )
#  test_id                        :decimal(38, )    not null, primary key
#
# Foreign Keys
#
#  test_accredited_fk  (accredited_accreditation_id => accreditation.accreditation_id)
#  test_matrix_fk      (matrix_matrix_id => matrix.matrix_id)
#  test_technique_fk   (technique_techniqueid => techniques.techniqueid)
#  test_units_fk       (default_reporting_units_top => units.units_id)
#  test_units_fk2      (default_reporting_units_bottom => units.units_id)
#  test_units_fk3      (default_lod_units_top => units.units_id)
#  test_units_fk4      (default_lod_units_bottom => units.units_id)
#  test_units_fk5      (uncertainty_units_top => units.units_id)
#  test_units_fk6      (uncertainty_units_bottom => units.units_id)
#
module Sal
  class Test < SourceRecord
    self.table_name = "sal.tests"
    self.primary_key = "test_id"

    belongs_to :matrix, class_name: "Sal::Matrix", foreign_key: "matrix_matrix_id"
    belongs_to :technique, class_name: "Sal::Technique", foreign_key: "technique_techniqueid"
    belongs_to :accreditation, class_name: "Sal::Accreditation", foreign_key: "accredited_accreditation_id"
    belongs_to :lod_unit_top, class_name: "Sal::Unit", foreign_key: "default_lod_units_top", optional: true
    belongs_to :lod_unit_bottom, class_name: "Sal::Unit", foreign_key: "default_lod_units_bottom", optional: true
  end
end
