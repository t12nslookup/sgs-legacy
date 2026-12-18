# == Schema Information
#
# Table name: sal.attempt_labels
#
#  issue_number   :decimal(38, )
#  attempt_id     :decimal(38, )    not null, primary key
#  quote_quote_id :decimal(38, )    not null
#
module Sal
  class AttemptLabel < SourceRecord
    self.table_name = "sal.attempt_labels"
    self.primary_key = "attempt_id"

    def quote_number
      "#{quote_quote_id.to_i}-#{issue_number.to_i}"
    end
  end
end
