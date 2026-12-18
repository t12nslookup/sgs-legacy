# == Schema Information
#
# Table name: sal.test_on_sample_type
#
#  type_name :string(240)      not null
#  type_id   :decimal(, )      not null, primary key
#
module Sal
  class TestOnSampleType < SourceRecord
    self.table_name = "sal.test_on_sample_type"
    self.primary_key = "type_id"
  end
end
