# == Schema Information
#
# Table name: sal.attempts
#
#  accessed_time               :datetime         not null
#  append_expanded_suites      :decimal(38, )
#  append_full_terms           :string(5)
#  append_full_termsi          :decimal(, )
#  append_method_statements    :decimal(38, )
#  append_quote_contents       :decimal(, )
#  append_quote_summary        :decimal(, )
#  bottom_text                 :string(1500)
#  client_reference            :string(240)
#  current_state               :decimal(38, )    not null
#  display_total               :decimal(38, )
#  incremental_quote           :decimal(, )      not null
#  issue_number                :decimal(38, )
#  minimum_invoice             :decimal(, )
#  minimum_sample              :decimal(, )
#  quote_media                 :decimal(38, )
#  quote_style                 :decimal(38, )
#  quote_style_version         :decimal(38, )
#  quoter                      :string(240)      not null
#  stage1_days                 :decimal(38, )
#  stage2_days                 :decimal(38, )
#  stage2_percent              :decimal(, )
#  stage3_days                 :decimal(38, )
#  stage3_percent              :decimal(, )
#  template_template_id_footer :decimal(38, )
#  top_text                    :string(1500)
#  attempt_id                  :decimal(38, )    not null, primary key
#  cntct_contact_id            :decimal(, )
#  quote_quote_id              :decimal(38, )    not null, indexed
#
# Indexes
#
#  archive_attempts_quote  (quote_quote_id)
#
# Foreign Keys
#
#  attempt_quote_fk  (quote_quote_id => quotes.quote_id)
#
module Sal
  class Attempt < SourceRecord
    self.table_name = "sal.attempts"
    self.primary_key = "attempt_id"

    belongs_to :quote, class_name: "Sal::Quote", foreign_key: "quote_quote_id", inverse_of: :attempts
    has_many :quote_groups, class_name: "Sal::QuoteGroup", foreign_key: "attempt_attempt_id", inverse_of: :attempt
    has_many :quote_items, class_name: "Sal::QuoteItem", foreign_key: "attempt_attempt_id", inverse_of: :attempt
    has_many :turn_arounds, class_name: "Sal::TurnAround", foreign_key: "attempt_attempt_id", inverse_of: :attempt

    alias_attribute :issued_at, :accessed_time
  end
end
