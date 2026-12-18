# == Schema Information
#
# Table name: sal_client.registered_samples
#
#  id                         :decimal(38, )    not null, primary key
#  date_of_production         :datetime
#  date_of_test               :datetime         indexed
#  expired_at                 :datetime
#  name                       :string(255)
#  price                      :decimal(, )
#  printed                    :decimal(1, )
#  created_at                 :datetime         indexed
#  updated_at                 :datetime
#  Job_id                     :decimal(38, )    indexed
#  contact_id                 :decimal(38, )    indexed
#  current_location_id        :decimal(38, )
#  product_id                 :decimal(38, )
#  product_name_id            :decimal(38, )
#  product_test_schedule_id   :decimal(38, )
#  quote_id                   :decimal(38, )
#  receipt_id                 :decimal(38, )
#  registered_sample_study_id :decimal(38, )
#  retest_id                  :decimal(38, )
#  sample_id                  :decimal(38, )    indexed
#  test_schedule_id           :decimal(38, )
#  testing_type_id            :decimal(38, )
#  trigger_set_id             :decimal(38, )
#  trivial_matrix_id          :decimal(38, )
#
# Indexes
#
#  archive_registered_contact    (contact_id)
#  archive_registered_created    (created_at)
#  archive_registered_job        (Job_id)
#  archive_registered_sample     (sample_id)
#  archive_registered_test_date  (date_of_test)
#
# Foreign Keys
#
#  fk_rails_...  (contact_id => contacts.contact_id)
#  fk_rails_...  (product_id => products.id)
#  fk_rails_...  (product_name_id => product_names.id)
#  fk_rails_...  (receipt_id => receipts.recieve_id)
#  fk_rails_...  (sample_id => samples.sample_id)
#  fk_rails_...  (test_schedule_id => test_schedules.id)
#  fk_rails_...  (trigger_set_id => trigger_sets.id)
#
module SalClient
  class RegisteredSample < Sal::SourceRecord
    self.table_name = "sal_client.registered_samples"
    self.primary_key = "id"
  end
end
