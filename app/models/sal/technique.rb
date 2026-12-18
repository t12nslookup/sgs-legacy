# == Schema Information
#
# Table name: sal.techniques
#
#  default_dataloadname :string(5)
#  expired              :decimal(38, )    not null
#  plate_weight         :decimal(, )
#  postfix              :string(240)
#  prefix               :string(240)
#  short_technique_name :string(240)      not null
#  sort_order           :decimal(38, )
#  subcontracted_to     :decimal(3, )
#  technique_name       :string(240)      not null
#  techniqueid          :decimal(38, )    not null, primary key
#  when_created         :datetime         not null
#  who_created          :string(240)      not null
#
module Sal
  class Technique < SourceRecord
    self.table_name = "sal.techniques"
    self.primary_key = "techniqueid"
  end
end
