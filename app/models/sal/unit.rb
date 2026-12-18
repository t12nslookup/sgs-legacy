# == Schema Information
#
# Table name: sal.units
#
#  multiplier   :decimal(, )      not null
#  name         :string(240)      not null
#  textname     :string(240)
#  base_unit_id :decimal(, )
#  units_id     :decimal(38, )    not null, primary key
#
module Sal
  class Unit < SourceRecord
    self.table_name = "sal.units"
    self.primary_key = "units_id"
  end
end
