# == Schema Information
#
# Table name: sal.turn_around
#
#  expired             :decimal(38, )    not null
#  attempt_attempt_id  :decimal(38, )    not null, indexed
#  stdturn_std_turn_id :decimal(38, )    not null
#  turn_id             :decimal(38, )    not null, primary key
#
# Indexes
#
#  archive_turnaround_attempt  (attempt_attempt_id)
#
# Foreign Keys
#
#  turnaround_attempt_fk  (attempt_attempt_id => attempts.attempt_id)
#  turnaround_stdturn_fk  (stdturn_std_turn_id => standard_turn_arounds.std_turn_id)
#
module Sal
  class TurnAround < SourceRecord
    self.table_name = "sal.turn_around"
    self.primary_key = "turn_id"

    belongs_to :attempt, class_name: "Sal::Attempt", foreign_key: "attempt_attempt_id", inverse_of: :turn_arounds
    belongs_to :standard_turn_around, class_name: "Sal::StandardTurnAround", foreign_key: "stdturn_std_turn_id"
  end
end
