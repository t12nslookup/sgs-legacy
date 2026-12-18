# == Schema Information
#
# Table name: sal.sample_classification
#
#  ags_code            :string(240)      not null
#  description         :string(240)      not null
#  validationstate     :decimal(, )
#  class_id            :decimal(38, )    not null, primary key
#  classgroup_group_id :decimal(38, )    not null
#  com_branch_id       :decimal(38, )    not null
#
module Sal
  class SampleClassification < SourceRecord
    self.table_name = "sal.sample_classification"
    self.primary_key = "class_id"
  end
end
