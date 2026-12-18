# == Schema Information
#
# Table name: quote_price_breaks
#
#  id             :bigint           not null, primary key
#  break_level    :decimal(, )
#  rate           :decimal(, )
#  quote_group_id :bigint           not null, indexed
#
# Indexes
#
#  index_quote_price_breaks_on_quote_group_id  (quote_group_id)
#
# Foreign Keys
#
#  fk_rails_...  (quote_group_id => quote_groups.id)
#
class QuotePriceBreak < ApplicationRecord
  belongs_to :quote_group
end
