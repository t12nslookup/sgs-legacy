# == Schema Information
#
# Table name: sal.attempt_history
#
#  child_attempt  :decimal(38, )    not null, indexed
#  parent_attempt :decimal(38, )    not null, indexed
#  supercedes     :decimal(38, )    not null
#  history_id     :decimal(38, )    not null, primary key
#
# Indexes
#
#  index_attempt_history_on_child_attempt   (child_attempt)
#  index_attempt_history_on_parent_attempt  (parent_attempt)
#
module Sal
  class AttemptHistory < SourceRecord
    self.table_name = "sal.attempt_history"
    self.primary_key = "history_id"
  end
end
