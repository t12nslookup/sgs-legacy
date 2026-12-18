# == Schema Information
#
# Table name: quote_groups
#
#  id                     :bigint           not null, primary key
#  direct_price           :decimal(, )
#  expand_inline          :integer
#  expected_no_of_samples :integer
#  group_comment          :text
#  group_name             :string
#  matrix_name            :string
#  quote_as_group         :integer
#  quoteitem_count        :integer
#  sort_order             :integer
#  matrix_id              :bigint
#  parent_group_id        :bigint
#  quote_snapshot_id      :bigint           not null, indexed
#
# Indexes
#
#  index_quote_groups_on_quote_snapshot_id  (quote_snapshot_id)
#
# Foreign Keys
#
#  fk_rails_...  (quote_snapshot_id => quote_snapshots.id)
#
class QuoteGroup < ApplicationRecord
  belongs_to :quote_snapshot
  has_many :quote_items, dependent: :delete_all
  has_many :quote_price_breaks, dependent: :delete_all
end
