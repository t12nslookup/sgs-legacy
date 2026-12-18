# == Schema Information
#
# Table name: quote_turnarounds
#
#  id                :bigint           not null, primary key
#  surcharge         :decimal(, )
#  turnaround_days   :decimal(, )
#  quote_snapshot_id :bigint           not null, indexed
#
# Indexes
#
#  index_quote_turnarounds_on_quote_snapshot_id  (quote_snapshot_id)
#
# Foreign Keys
#
#  fk_rails_...  (quote_snapshot_id => quote_snapshots.id)
#
class QuoteTurnaround < ApplicationRecord
  belongs_to :quote_snapshot
end
