# == Schema Information
#
# Table name: sal.tests_on_samples
#
#  expired            :decimal(38, )    not null
#  product_product_id :decimal(, )
#  quoteitem_item_id  :decimal(38, )    not null
#  sample_sample_id   :decimal(38, )    indexed
#  test_on_sample_id  :decimal(38, )    not null, primary key
#  type_type_id       :decimal(, )
#
# Indexes
#
#  archive_tests_on_samples_sample  (sample_sample_id)
#
# Foreign Keys
#
#  sys_c0078621            (type_type_id => test_on_sample_type.type_id)
#  test4samp_quoteitem_fk  (quoteitem_item_id => sal.quote_items.item_id)
#  test4samp_sample_fk     (sample_sample_id => samples.sample_id)
#
module Sal
  class TestOnSample < SourceRecord
    self.table_name = "sal.tests_on_samples"
    self.primary_key = "test_on_sample_id"

    belongs_to :sample, class_name: "Sal::Sample", foreign_key: "sample_sample_id",
                        inverse_of: :tests_on_samples, optional: true
    belongs_to :quote_item, class_name: "Sal::QuoteItem", foreign_key: "quoteitem_item_id"
    belongs_to :assignment_type, class_name: "Sal::TestOnSampleType", foreign_key: "type_type_id", optional: true
  end
end
