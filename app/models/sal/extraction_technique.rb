# == Schema Information
#
# Table name: sal.extraction_techniques
#
#  dataloadname       :string(10)
#  expired            :decimal(38, )    not null
#  extraction_comment :string(240)
#  full_name          :string(240)      not null
#  short_name         :string(6)        not null
#  to_matrix          :decimal(38, )
#  when_created       :datetime         not null
#  who_created        :string(240)      not null
#  extraction_id      :decimal(38, )    not null, primary key
#
# Foreign Keys
#
#  extraction_trivialmat_fk  (to_matrix => trivial_matrix.trivial_id)
#
module Sal
  class ExtractionTechnique < SourceRecord
    self.table_name = "sal.extraction_techniques"
    self.primary_key = "extraction_id"
  end
end
