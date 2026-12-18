# == Schema Information
#
# Table name: sal.receipts
#
#  attention_of_user        :string(240)
#  carrier                  :string(240)
#  carrier_reference        :string(240)
#  class_of_item            :decimal(38, )    not null
#  date_received            :datetime         not null
#  description_of_items     :string(240)      not null
#  need_quote               :decimal(38, )    not null
#  number_of_items          :decimal(38, )    not null
#  purchase_order_reference :string(240)
#  reason                   :string(2000)
#  received_by              :string(240)      not null
#  sender                   :string(240)
#  sender_reference         :string(240)
#  used_up                  :decimal(38, )
#  cntct_contact_id         :decimal(38, )
#  job_job_id               :decimal(38, )
#  recieve_id               :decimal(38, )    not null, primary key
#
module Sal
  class Receipt < SourceRecord
    self.table_name = "sal.receipts"
    self.primary_key = "recieve_id"
  end
end
