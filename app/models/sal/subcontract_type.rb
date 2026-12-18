# == Schema Information
#
# Table name: sal.subcontracttype
#
#  description        :string(240)
#  expired            :decimal(38, )
#  name               :string(50)
#  reportcode         :string(3)
#  subcontracttype_id :decimal(38, )    not null, primary key
#
module Sal
  class SubcontractType < SourceRecord
    self.table_name = "sal.subcontracttype"
    self.primary_key = "subcontracttype_id"
  end
end
