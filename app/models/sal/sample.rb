# == Schema Information
#
# Table name: sal.samples
#
#  actioner                 :string(240)
#  client_class             :decimal(38, )
#  combined_sample          :decimal(38, )
#  condition_of_sample      :string(240)
#  customer_depth           :string(240)
#  customer_location        :string(240)
#  customer_ref             :string(240)
#  dawn_api_flag            :string(1)
#  easting                  :string(240)
#  elevation                :string(240)
#  expired                  :decimal(38, )    not null
#  leachate_parent          :decimal(38, )
#  northing                 :string(240)
#  on_hold                  :decimal(38, )    not null
#  our_class                :decimal(38, )
#  sample_number            :decimal(, )      not null
#  sampled_date             :datetime
#  sampler                  :string(240)
#  storage                  :decimal(38, )    not null
#  storage_x                :string(4)
#  storage_y                :decimal(5, )
#  testnname_string         :string(2000)
#  when_created             :datetime
#  extraction_extraction_id :decimal(38, )
#  outlook_outlook_id       :decimal(38, )
#  sample_id                :decimal(38, )    not null, primary key
#  sample_sample_id         :decimal(38, )
#  sample_view_id           :decimal(38, )
#  sampletype_type_id       :decimal(38, )
#  suite_suite_id           :decimal(38, )
#  trivialmat_trivial_id    :decimal(38, )    not null
#  wind_wind_id             :decimal(38, )
#
# Foreign Keys
#
#  sample_extraction_fk   (extraction_extraction_id => extraction_techniques.extraction_id)
#  sample_sample_fk       (sample_sample_id => samples.sample_id)
#  sample_sample_fk2      (leachate_parent => samples.sample_id)
#  sample_sampleclas_fk   (client_class => sample_classification.class_id)
#  sample_sampleclas_fk2  (our_class => sample_classification.class_id)
#  sample_sampletype_fk   (sampletype_type_id => sample_types.type_id)
#  sample_trivialmat_fk   (trivialmat_trivial_id => trivial_matrix.trivial_id)
#  sys_c0051987           (sample_view_id => samples.sample_id)
#
module Sal
  class Sample < SourceRecord
    self.table_name = "sal.samples"
    self.primary_key = "sample_id"

    belongs_to :trivial_matrix, class_name: "Sal::TrivialMatrix", foreign_key: "trivialmat_trivial_id"
    belongs_to :classification, class_name: "Sal::SampleClassification", foreign_key: "our_class", optional: true
    belongs_to :sample_type, class_name: "Sal::SampleType", foreign_key: "sampletype_type_id", optional: true
    belongs_to :extraction, class_name: "Sal::ExtractionTechnique", foreign_key: "extraction_extraction_id", optional: true
    belongs_to :leachate_parent_sample, class_name: "Sal::Sample", foreign_key: "leachate_parent", optional: true
    has_many :sample_issues, class_name: "Sal::SampleIssue", foreign_key: "sample_sample_id", inverse_of: :sample
    has_many :tests_on_samples, class_name: "Sal::TestOnSample", foreign_key: "sample_sample_id", inverse_of: :sample
    has_many :sample_attributes, class_name: "Sal::SampleAttribute", foreign_key: "sample_sample_id", inverse_of: :sample

    alias_attribute :customer_reference, :customer_ref
    alias_attribute :condition, :condition_of_sample
    alias_attribute :depth, :customer_depth
    alias_attribute :location, :customer_location
  end
end
