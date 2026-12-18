# == Schema Information
#
# Table name: sal.sample_types
#
#  chargable   :decimal(, )      not null
#  code        :string(240)      not null
#  description :string(240)      not null
#  type_id     :decimal(38, )    not null, primary key
#
module Sal
  class SampleType < SourceRecord
    self.table_name = "sal.sample_types"
    self.primary_key = "type_id"
  end
end
