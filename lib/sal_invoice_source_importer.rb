require_relative "sal_selection_importer"

# Imports every invoice that touches the jobs already copied locally: the invoices
# themselves, their monthly parents, the combined and credit-note children of those,
# and the reference tables needed to display them. Existing rows are updated.
#
# Rows that point at jobs or quote items that are not copied locally (for example the
# other jobs on a monthly invoice) cannot satisfy the local foreign keys, so only the
# invoice header is kept for those invoices.
class SalInvoiceSourceImporter < SalSelectionImporter
  KIND = "invoice".freeze
  ROOT_TABLE = "INVOICES".freeze
  ROOT_ID_COLUMN = "invoice_id".freeze
  ANY_SELECTED = "EXISTS (SELECT 1 FROM sal.invoices i WHERE i.invoice_id IN (%1$s))".freeze
  CONTACT_IDS = <<~SQL.squish.freeze
    SELECT i.cntct_contact_id FROM sal.invoices i WHERE i.invoice_id IN (%1$s)
    UNION SELECT i.send_invoice_to FROM sal.invoices i WHERE i.invoice_id IN (%1$s)
    UNION SELECT i.invoicecontact FROM sal.invoices i WHERE i.invoice_id IN (%1$s)
  SQL
  BRANCH_IDS = "SELECT c.com_branch_id FROM sal.contacts c WHERE c.contact_id IN (#{CONTACT_IDS})".freeze
  CHUNK = 900

  def initialize(oracle, connection)
    super
    @job_issue_ids = connection.select_values("SELECT jobissue_id FROM sal.jobissue").map(&:to_i)
  end

  # Returns the invoice IDs to import for the locally copied jobs.
  def invoice_ids_for_jobs
    raise "No jobs have been imported" if @job_issue_ids.empty?

    @oracle.exec("SET TRANSACTION READ ONLY")
    seeds = fetch_ids("SELECT DISTINCT invoice_invoice_id FROM sal.invoices_to_jobs WHERE jobissue_jobissue_id IN (%s)", @job_issue_ids)
    with_parents = seeds | fetch_ids("SELECT invoice_invoice_id FROM sal.invoices WHERE invoice_id IN (%s) AND invoice_invoice_id IS NOT NULL", seeds)
    with_parents | fetch_ids("SELECT invoice_id FROM sal.invoices WHERE invoice_invoice_id IN (%s)", with_parents)
  ensure
    @oracle.rollback
  end

  def import!(invoice_ids)
    super(invoice_ids, append: true)
  end

  private

  def queries
    local_jobs = @job_issue_ids.join(", ")
    local_invoices = "SELECT j.invoice_invoice_id FROM sal.invoices_to_jobs j WHERE j.jobissue_jobissue_id IN (#{local_jobs})"
    {
      "INVOICE_TYPES" => "SELECT t.* FROM sal.invoice_types t WHERE #{ANY_SELECTED}",
      "CURRENCIES" => "SELECT c.* FROM sal.currencies c WHERE #{ANY_SELECTED}",
      "COMPANIES" => <<~SQL.squish,
        SELECT co.* FROM sal.companies co
        WHERE co.company_id IN (SELECT b.cmpny_company_id FROM sal.company_branches b WHERE b.branch_id IN (#{BRANCH_IDS}))
      SQL
      "COMPANY_BRANCHES" => "SELECT b.* FROM sal.company_branches b WHERE b.branch_id IN (#{BRANCH_IDS})",
      "PEOPLE" => <<~SQL.squish,
        SELECT p.* FROM sal.people p
        WHERE p.person_id IN (SELECT c.person_person_id FROM sal.contacts c WHERE c.contact_id IN (#{CONTACT_IDS}))
      SQL
      "CONTACTS" => "SELECT c.* FROM sal.contacts c WHERE c.contact_id IN (#{CONTACT_IDS})",
      "INVOICES" => "SELECT i.* FROM sal.invoices i WHERE i.invoice_id IN (%1$s) ORDER BY i.invoice_id",
      "INVOICE_ITEMS" => <<~SQL.squish,
        SELECT i.* FROM sal.invoice_items i
        WHERE i.invoice_invoice_id IN (%1$s) AND i.invoice_invoice_id IN (#{local_invoices})
      SQL
      "INVOICES_TO_JOBS" => <<~SQL.squish,
        SELECT j.* FROM sal.invoices_to_jobs j
        WHERE j.invoice_invoice_id IN (%1$s) AND j.jobissue_jobissue_id IN (#{local_jobs})
          AND (j.associated_invoice IS NULL OR j.associated_invoice IN (%1$s))
      SQL
      "INVOICE_DELIVERY" => "SELECT d.* FROM sal.invoice_delivery d WHERE d.invoice_invoice_id IN (%1$s)"
    }
  end

  def update_existing?
    true
  end

  def fetch_ids(sql, ids)
    ids.each_slice(CHUNK).flat_map do |slice|
      binds = slice.each_index.map { |index| ":id#{index}" }
      cursor = @oracle.parse(format(sql, binds.join(", ")))
      slice.each_with_index { |id, index| cursor.bind_param(binds[index], id) }
      cursor.exec
      rows = []
      while (row = cursor.fetch)
        rows << row.first.to_i
      end
      cursor.close
      rows
    end.uniq
  end
end
