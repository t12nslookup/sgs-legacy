# == Schema Information
#
# Table name: sal.quote_items
#
#  associated_text            :string(240)
#  discount_rate              :decimal(, )
#  expected_no_of_samples     :decimal(38, )
#  expired                    :decimal(38, )    not null
#  hidden                     :decimal(, )      not null
#  no_of_duplicates           :decimal(38, )
#  position                   :decimal(38, )
#  price_level_2_break        :decimal(38, )
#  price_level_2_price        :decimal(, )
#  price_level_2_ticked       :decimal(38, )
#  price_level_3_break        :decimal(38, )
#  price_level_3_price        :decimal(, )
#  price_level_3_ticked       :decimal(38, )
#  price_level_4_break        :decimal(38, )
#  price_level_4_price        :decimal(, )
#  price_level_4_ticked       :decimal(38, )
#  quote_price                :decimal(, )      not null
#  quote_price_2026_new       :decimal(, )
#  quote_price_2026_old       :decimal(, )
#  quote_price_bkup           :decimal(, )
#  quote_price_by             :decimal(, )
#  quote_price_by_2026        :decimal(, )
#  quote_price_by_2026_new    :decimal(, )
#  quote_price_old            :decimal(, )
#  quote_price_old2           :decimal(, )
#  quote_price_updated        :datetime
#  quoteitem_comment          :string(240)
#  subcontracted              :decimal(, )
#  trigger_level              :decimal(38, )
#  turn_around_time           :decimal(38, )
#  update_2026_nov_flag       :string(1)
#  attempt_attempt_id         :decimal(38, )    not null, indexed
#  item_id                    :decimal(38, )    not null, primary key
#  product_product_id         :decimal(, )
#  quotegroup_quotegroup_id   :decimal(, )      indexed
#  suite_suite_id             :decimal(38, )
#  testnname_test_and_name_id :decimal(38, )
#
# Indexes
#
#  archive_quote_items_attempt  (attempt_attempt_id)
#  archive_quote_items_group    (quotegroup_quotegroup_id)
#
# Foreign Keys
#
#  quoteitem_attempt_fk    (attempt_attempt_id => attempts.attempt_id)
#  quoteitem_testnname_fk  (testnname_test_and_name_id => tests_and_names.test_and_name_id)
#  sys_c0027577            (quotegroup_quotegroup_id => quotegroup.quotegroup_id)
#
module Sal
  class QuoteItem < SourceRecord
    self.table_name = "sal.quote_items"
    self.primary_key = "item_id"

    belongs_to :attempt, class_name: "Sal::Attempt", foreign_key: "attempt_attempt_id", inverse_of: :quote_items
    belongs_to :quote_group, class_name: "Sal::QuoteGroup", foreign_key: "quotegroup_quotegroup_id",
                             inverse_of: :quote_items, optional: true
    belongs_to :test_and_name, class_name: "Sal::TestAndName", foreign_key: "testnname_test_and_name_id", optional: true
  end
end
