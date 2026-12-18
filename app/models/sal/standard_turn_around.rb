# == Schema Information
#
# Table name: sal.standard_turn_arounds
#
#  date_created       :datetime         not null
#  default_turnaround :decimal(38, )    not null
#  expired            :decimal(38, )    not null
#  surcharge          :decimal(, )      not null
#  turnaround_days    :decimal(38, )    not null
#  who_created        :string(240)      not null
#  cmpny_company_id   :decimal(38, )
#  std_turn_id        :decimal(38, )    not null, primary key
#
module Sal
  class StandardTurnAround < SourceRecord
    self.table_name = "sal.standard_turn_arounds"
    self.primary_key = "std_turn_id"
  end
end
