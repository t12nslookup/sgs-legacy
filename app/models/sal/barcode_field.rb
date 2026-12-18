# == Schema Information
#
# Table name: sal.barcodefield
#
#  barcode              :string(10)       not null
#  editable             :decimal(, )
#  expired              :decimal(, )      not null
#  hidden               :decimal(, )
#  name                 :string(40)
#  barcodefield_id      :decimal(, )      not null, primary key
#  barcodefield_type_id :decimal(, )
#
module Sal
  class BarcodeField < SourceRecord
    self.table_name = "sal.barcodefield"
    self.primary_key = "barcodefield_id"
  end
end
