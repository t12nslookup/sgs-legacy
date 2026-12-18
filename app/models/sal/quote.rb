# == Schema Information
#
# Table name: sal.quotes
#
#  creation_date    :datetime         not null
#  current_attempt  :decimal(38, )
#  current_state    :decimal(38, )
#  first_job_date   :datetime
#  job_number       :decimal(38, )
#  sub_contracted   :decimal(38, )
#  cntct_contact_id :decimal(38, )    not null
#  contact_view_id  :decimal(38, )    not null
#  quote_id         :decimal(38, )    not null, primary key
#
# Foreign Keys
#
#  quote_attempt_fk  (current_attempt => attempts.attempt_id) DEFERRABLE INITIALLY DEFERRED
#
module Sal
  class Quote < SourceRecord
    self.table_name = "sal.quotes"
    self.primary_key = "quote_id"

    has_many :attempts, class_name: "Sal::Attempt", foreign_key: "quote_quote_id", inverse_of: :quote
    belongs_to :current_attempt_record, class_name: "Sal::Attempt", foreign_key: "current_attempt", optional: true
  end
end
