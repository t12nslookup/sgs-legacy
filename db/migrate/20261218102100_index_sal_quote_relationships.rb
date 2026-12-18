class IndexSalQuoteRelationships < ActiveRecord::Migration[8.1]
  def change
    add_index "sal.attempts", :quote_quote_id, name: "archive_attempts_quote"
    add_index "sal.quotegroup", :attempt_attempt_id, name: "archive_quotegroup_attempt"
    add_index "sal.quotegroup", :parent_quotegroup, name: "archive_quotegroup_parent"
    add_index "sal.quote_items", :attempt_attempt_id, name: "archive_quote_items_attempt"
    add_index "sal.quote_items", :quotegroup_quotegroup_id, name: "archive_quote_items_group"
    add_index "sal.pricebreak", :quotegroup_quotegroup_id, name: "archive_pricebreak_group"
    add_index "sal.turn_around", :attempt_attempt_id, name: "archive_turnaround_attempt"
  end
end
