require_relative "sal_selection_importer"

class SalQuoteSourceImporter < SalSelectionImporter
  KIND = "quote".freeze
  ROOT_TABLE = "QUOTES".freeze
  ROOT_ID_COLUMN = "quote_id".freeze
  ATTEMPT_IDS = "SELECT a.attempt_id FROM sal.attempts a WHERE a.quote_quote_id IN (%1$s)".freeze
  CORRESPONDENCE_IDS = "SELECT c.correspondence_id FROM sal.attempt_to_correspondence c WHERE c.attempt_attempt_id IN (#{ATTEMPT_IDS})".freeze
  PRODUCT_IDS = "SELECT i.product_product_id FROM sal.quote_items i WHERE i.attempt_attempt_id IN (#{ATTEMPT_IDS})".freeze
  PRODUCT_CONTACT_IDS = "SELECT p.cntct_contact_id FROM sal.product p WHERE p.product_id IN (#{PRODUCT_IDS})".freeze
  BRANCH_IDS = <<~SQL.squish.freeze
    SELECT c.com_branch_id FROM sal.contacts c WHERE c.contact_id IN (#{PRODUCT_CONTACT_IDS})
    UNION
    SELECT cb.branch_view_id FROM sal.company_branches cb JOIN sal.contacts c ON c.com_branch_id = cb.branch_id
    WHERE c.contact_id IN (#{PRODUCT_CONTACT_IDS})
  SQL
  ANY_SELECTED_QUOTE = "EXISTS (SELECT 1 FROM sal.quotes q WHERE q.quote_id IN (%1$s))".freeze

  QUERIES = {
    "COMPANIES" => "SELECT DISTINCT co.* FROM sal.company_branches b JOIN sal.companies co ON co.company_id = b.cmpny_company_id WHERE b.branch_id IN (#{BRANCH_IDS})",
    "COMPANY_BRANCHES" => "SELECT b.* FROM sal.company_branches b WHERE b.branch_id IN (#{BRANCH_IDS})",
    "CONTACTS" => "SELECT c.* FROM sal.contacts c WHERE c.contact_id IN (#{PRODUCT_CONTACT_IDS})",
    "PRODUCT" => "SELECT p.* FROM sal.product p WHERE p.product_id IN (#{PRODUCT_IDS})",
    "QUOTES" => "SELECT q.* FROM sal.quotes q WHERE q.quote_id IN (%1$s)",
    "ATTEMPTS" => "SELECT a.* FROM sal.attempts a WHERE a.quote_quote_id IN (%1$s)",
    "QUOTEGROUP" => <<~SQL.squish,
      SELECT g.* FROM sal.quotegroup g
      WHERE EXISTS (SELECT 1 FROM sal.attempts a
                    WHERE a.attempt_id = g.attempt_attempt_id AND a.quote_quote_id IN (%1$s))
    SQL
    "QUOTE_ITEMS" => <<~SQL.squish,
      SELECT i.* FROM sal.quote_items i
      WHERE EXISTS (SELECT 1 FROM sal.attempts a
                    WHERE a.attempt_id = i.attempt_attempt_id AND a.quote_quote_id IN (%1$s))
    SQL
    "PRICEBREAK" => <<~SQL.squish,
      SELECT p.* FROM sal.pricebreak p
      WHERE EXISTS (SELECT 1 FROM sal.quotegroup g JOIN sal.attempts a ON a.attempt_id = g.attempt_attempt_id
                    WHERE g.quotegroup_id = p.quotegroup_quotegroup_id AND a.quote_quote_id IN (%1$s))
    SQL
    "STANDARD_TURN_AROUNDS" => <<~SQL.squish,
      SELECT s.* FROM sal.standard_turn_arounds s
      WHERE EXISTS (SELECT 1 FROM sal.turn_around t JOIN sal.attempts a ON a.attempt_id = t.attempt_attempt_id
                    WHERE t.stdturn_std_turn_id = s.std_turn_id AND a.quote_quote_id IN (%1$s))
    SQL
    "TURN_AROUND" => <<~SQL.squish,
      SELECT t.* FROM sal.turn_around t
      WHERE EXISTS (SELECT 1 FROM sal.attempts a
                    WHERE a.attempt_id = t.attempt_attempt_id AND a.quote_quote_id IN (%1$s))
    SQL
    "ATTEMPT_HISTORY" => <<~SQL.squish,
      SELECT h.* FROM sal.attempt_history h
      WHERE EXISTS (SELECT 1 FROM sal.attempts a
                    WHERE a.attempt_id IN (h.parent_attempt, h.child_attempt) AND a.quote_quote_id IN (%1$s))
    SQL
    # Quote number and issue of every attempt linked by history, including quotes not otherwise imported.
    "ATTEMPT_LABELS" => <<~SQL.squish,
      SELECT DISTINCT l.attempt_id, l.quote_quote_id, l.issue_number
      FROM sal.attempt_history h JOIN sal.attempts l ON l.attempt_id = h.parent_attempt OR l.attempt_id = h.child_attempt
      WHERE h.parent_attempt IN (#{ATTEMPT_IDS}) OR h.child_attempt IN (#{ATTEMPT_IDS})
    SQL
    "ATTEMPT_TO_CORRESPONDENCE" => <<~SQL.squish,
      SELECT c.* FROM sal.attempt_to_correspondence c
      WHERE EXISTS (SELECT 1 FROM sal.attempts a
                    WHERE a.attempt_id = c.attempt_attempt_id AND a.quote_quote_id IN (%1$s))
    SQL
    "CORRESPONDENCE" => "SELECT c.* FROM sal.correspondence c WHERE c.correspondence_id IN (#{CORRESPONDENCE_IDS})",
    "CORRESPONDENCE_NOTE" => "SELECT n.* FROM sal.correspondence_note n WHERE n.correspondence_id IN (#{CORRESPONDENCE_IDS})",
    "CORRESPONDENCE_STATE" => <<~SQL.squish,
      SELECT s.* FROM sal.correspondence_state s
      WHERE s.correspondence_note_id IN (SELECT n.note_id FROM sal.correspondence_note n
                                         WHERE n.correspondence_id IN (#{CORRESPONDENCE_IDS}))
    SQL
    # Small lookup tables are copied whole; the EXISTS clause only keeps the bind variables used.
    "CORRESPONDENCE_STATE_NAMES" => "SELECT s.* FROM sal.correspondence_state_names s WHERE #{ANY_SELECTED_QUOTE}",
    "SUBCONTRACTTYPE" => "SELECT s.* FROM sal.subcontracttype s WHERE #{ANY_SELECTED_QUOTE}",
    "COMPANY_GROUP" => "SELECT g.* FROM sal.company_group g WHERE #{ANY_SELECTED_QUOTE}",
    "COMPANY_TO_GROUP" => "SELECT g.* FROM sal.company_to_group g WHERE #{ANY_SELECTED_QUOTE}"
  }.freeze
end
