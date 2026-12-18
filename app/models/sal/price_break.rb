# == Schema Information
#
# Table name: sal.pricebreak
#
#  breaklevel               :decimal(, )      not null
#  expired                  :decimal(, )      not null
#  rate                     :decimal(, )      not null
#  pricebreak_id            :decimal(, )      not null, primary key
#  quotegroup_quotegroup_id :decimal(, )      not null, indexed
#
# Indexes
#
#  archive_pricebreak_group  (quotegroup_quotegroup_id)
#
# Foreign Keys
#
#  sys_c0028126  (quotegroup_quotegroup_id => quotegroup.quotegroup_id)
#
module Sal
  class PriceBreak < SourceRecord
    self.table_name = "sal.pricebreak"
    self.primary_key = "pricebreak_id"

    belongs_to :quote_group, class_name: "Sal::QuoteGroup", foreign_key: "quotegroup_quotegroup_id", inverse_of: :price_breaks

    alias_attribute :break_level, :breaklevel
  end
end
