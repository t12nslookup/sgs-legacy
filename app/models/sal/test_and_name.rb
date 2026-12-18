# == Schema Information
#
# Table name: sal.tests_and_names
#
#  expired                :decimal(38, )    not null
#  limit_of_reporting     :decimal(, )
#  reporting_units_bottom :decimal(38, )
#  reporting_units_top    :decimal(38, )
#  stock_stock_code       :decimal(38, )
#  test_and_name_id       :decimal(38, )    not null, primary key
#  test_test_id           :decimal(38, )    not null
#  testname_testname_id   :decimal(38, )    not null
#
# Foreign Keys
#
#  testnname_test_fk      (test_test_id => tests.test_id)
#  testnname_testname_fk  (testname_testname_id => testnames.testname_id)
#  testnname_units_fk     (reporting_units_top => units.units_id)
#  testnname_units_fk2    (reporting_units_bottom => units.units_id)
#
module Sal
  class TestAndName < SourceRecord
    self.table_name = "sal.tests_and_names"
    self.primary_key = "test_and_name_id"

    belongs_to :test_definition, class_name: "Sal::Test", foreign_key: "test_test_id"
    belongs_to :test_name, class_name: "Sal::TestName", foreign_key: "testname_testname_id"
    belongs_to :reporting_unit_top, class_name: "Sal::Unit", foreign_key: "reporting_units_top", optional: true
    belongs_to :reporting_unit_bottom, class_name: "Sal::Unit", foreign_key: "reporting_units_bottom", optional: true

    def lod
      limit_of_reporting.nil? ? test_definition.default_lod : limit_of_reporting
    end

    def units_top_id
      reporting_units_top || test_definition.default_lod_units_top
    end

    def units_bottom_id
      reporting_units_bottom || test_definition.default_lod_units_bottom
    end

    def units_top_name
      (reporting_units_top ? reporting_unit_top : test_definition.lod_unit_top)&.name
    end

    def units_bottom_name
      (reporting_units_bottom ? reporting_unit_bottom : test_definition.lod_unit_bottom)&.name
    end

    def significant_figures
      test_definition.significant_figures&.to_i
    end

    def maximum_decimal_places
      test_definition.maximum_decimal_places&.to_i
    end

    def accreditation
      test_definition.accreditation.accreditation_name
    end

    def accreditation_reportcode
      test_definition.accreditation.reportcode
    end
  end
end
