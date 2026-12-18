# == Schema Information
#
# Table name: sal.matrix
#
#  actioner              :string(240)      not null
#  dataloadname          :string(9)
#  expired               :decimal(38, )    not null
#  matrix_name           :string(240)      not null
#  requires_date_sampled :decimal(, )
#  sample_density        :decimal(, )
#  when_created          :datetime         not null
#  matrix_id             :decimal(38, )    not null, primary key
#
module Sal
  class Matrix < SourceRecord
    self.table_name = "sal.matrix"
    self.primary_key = "matrix_id"
  end
end
