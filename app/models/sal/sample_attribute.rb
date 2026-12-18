# == Schema Information
#
# Table name: sal.sampleattribute
#
#  expired                      :decimal(, )      not null
#  explanation                  :string(50)
#  locked                       :decimal(, )      not null
#  value                        :string(140)
#  whencreated                  :datetime
#  whocreated                   :string(12)
#  barcodefield_barcodefield_id :decimal(, )      not null
#  sample_sample_id             :decimal(, )      not null, indexed
#  sampleattribute_id           :decimal(, )      not null, primary key
#
# Indexes
#
#  archive_sampleattribute_sample  (sample_sample_id)
#
# Foreign Keys
#
#  sys_c0027959  (sample_sample_id => samples.sample_id)
#  sys_c0027960  (barcodefield_barcodefield_id => barcodefield.barcodefield_id)
#
module Sal
  class SampleAttribute < SourceRecord
    self.table_name = "sal.sampleattribute"
    self.primary_key = "sampleattribute_id"

    # Oracle's unscaled NUMBER refers to samples' integer ID; normalize for Rails preloading.
    attribute :sample_sample_id, ActiveRecord::Type::DecimalWithoutScale.new

    belongs_to :sample, class_name: "Sal::Sample", foreign_key: "sample_sample_id", inverse_of: :sample_attributes
    belongs_to :barcode_field, class_name: "Sal::BarcodeField", foreign_key: "barcodefield_barcodefield_id"
  end
end
