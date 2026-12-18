# == Schema Information
#
# Table name: quote_snapshots
#
#  id                        :bigint           not null, primary key
#  accreditation_imported    :boolean          default(FALSE), not null
#  analysis_details_imported :boolean          default(FALSE), not null
#  bottom_text               :text
#  client_company            :string
#  client_contact            :string
#  client_fax                :string
#  client_phone              :string
#  client_reference          :string
#  currency_string           :string
#  display_total             :integer
#  extracted_at              :datetime         not null
#  issue_number              :integer
#  issued_at                 :datetime
#  minimum_invoice           :decimal(, )
#  minimum_sample            :decimal(, )
#  pricing_imported          :boolean          default(FALSE), not null
#  quoter_email              :string
#  quoter_name               :string
#  quoter_phone              :string
#  source_state_code         :integer
#  source_state_name         :string
#  top_text                  :text
#  customer_branch_id        :bigint
#  customer_id               :bigint           indexed
#  quote_id                  :bigint           not null
#  source_attempt_state_id   :bigint
#  source_current_attempt_id :bigint
#
# Indexes
#
#  index_quote_snapshots_on_customer_id  (customer_id)
#
# Foreign Keys
#
#  fk_rails_...  (customer_id => archive_customers.company_id)
#
class QuoteSnapshot < ApplicationRecord
  has_one :source_attempt, class_name: "Sal::Attempt", foreign_key: "attempt_id", primary_key: "id"
  has_many :quote_groups, dependent: :delete_all
  has_many :quote_turnarounds, dependent: :delete_all

  def reference
    "#{quote_id}-#{issue_number}"
  end
end
