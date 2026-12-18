# == Schema Information
#
# Table name: sal.accreditation
#
#  accreditation_name      :string(240)      not null
#  description             :string(240)      not null
#  detailed_subcontracting :decimal(, )
#  expired                 :decimal(38, )    not null
#  image_url               :string(240)
#  reportcode              :string(10)       not null
#  accreditation_id        :decimal(38, )    not null, primary key
#
module Sal
  class Accreditation < SourceRecord
    self.table_name = "sal.accreditation"
    self.primary_key = "accreditation_id"
  end
end
