# == Schema Information
#
# Table name: sal.testnames
#
#  acronym_name             :string(240)
#  cas_number_1             :decimal(38, )
#  cas_number_2             :decimal(38, )
#  cas_number_3             :decimal(38, )
#  cas_sum                  :decimal(38, )
#  expired                  :decimal(38, )    not null
#  full_test_name           :string(240)      not null
#  molecular_weight         :decimal(, )
#  personnel                :string(240)      not null
#  phonetic_name            :string(240)      not null
#  preferred                :decimal(38, )    not null
#  short_test_name          :string(240)      not null
#  testname_date            :datetime         not null
#  extraction_extraction_id :decimal(38, )
#  test_type_test_type_id   :decimal(38, )
#  testname_id              :decimal(38, )    not null, primary key
#  testnaming_naming_id     :decimal(38, )
#
module Sal
  class TestName < SourceRecord
    self.table_name = "sal.testnames"
    self.primary_key = "testname_id"
  end
end
