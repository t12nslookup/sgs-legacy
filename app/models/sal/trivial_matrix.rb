# == Schema Information
#
# Table name: sal.trivial_matrix
#
#  creator            :string(240)      not null
#  expired            :decimal(38, )    not null
#  regulatory_trivial :decimal(, )      not null
#  trivial_name       :string(240)      not null
#  when_created       :datetime         not null
#  matrix_matrix_id   :decimal(38, )    not null
#  trivial_id         :decimal(38, )    not null, primary key
#
# Foreign Keys
#
#  trivialmat_matrix_fk  (matrix_matrix_id => matrix.matrix_id)
#
module Sal
  class TrivialMatrix < SourceRecord
    self.table_name = "sal.trivial_matrix"
    self.primary_key = "trivial_id"
    belongs_to :matrix, class_name: "Sal::Matrix", foreign_key: "matrix_matrix_id"
  end
end
