# == Schema Information
#
# Table name: sal.quotegroup
#
#  associated_text        :string(240)
#  created_by             :decimal(, )      not null
#  expand_inline          :decimal(, )
#  expected_no_of_samples :decimal(, )
#  expired                :datetime
#  group_comment          :string(240)
#  group_name             :string(240)      not null
#  parent_quotegroup      :decimal(, )      indexed
#  quote_as_group         :decimal(, )
#  quoteitem_count        :decimal(, )
#  sort_order             :decimal(, )      not null
#  attempt_attempt_id     :decimal(38, )    not null, indexed
#  matrix_matrix_id       :decimal(38, )    not null
#  quotegroup_id          :decimal(, )      not null, primary key
#  suite_suite_id         :decimal(38, )
#
# Indexes
#
#  archive_quotegroup_attempt  (attempt_attempt_id)
#  archive_quotegroup_parent   (parent_quotegroup)
#
# Foreign Keys
#
#  sys_c0028123  (matrix_matrix_id => matrix.matrix_id)
#  sys_c0028124  (attempt_attempt_id => attempts.attempt_id)
#  sys_c0028125  (parent_quotegroup => quotegroup.quotegroup_id)
#
module Sal
  class QuoteGroup < SourceRecord
    self.table_name = "sal.quotegroup"
    self.primary_key = "quotegroup_id"

    belongs_to :attempt, class_name: "Sal::Attempt", foreign_key: "attempt_attempt_id", inverse_of: :quote_groups
    belongs_to :matrix, class_name: "Sal::Matrix", foreign_key: "matrix_matrix_id"
    belongs_to :parent_group, class_name: "Sal::QuoteGroup", foreign_key: "parent_quotegroup", optional: true
    has_many :quote_items, class_name: "Sal::QuoteItem", foreign_key: "quotegroup_quotegroup_id", inverse_of: :quote_group
    has_many :price_breaks, class_name: "Sal::PriceBreak", foreign_key: "quotegroup_quotegroup_id", inverse_of: :quote_group
  end
end
