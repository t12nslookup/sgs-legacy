# An invoice, monthly invoice, credit note or combined invoice rebuilt from the imported
# source tables, following SAL_View_Invoice.ShowInvoice in the original system.
class InvoiceDetail
  NORMAL = 1
  CREDIT_NOTE = 2
  COMBINED = 3
  MONTHLY_CREDIT_NOTE = 4
  MONTHLY = 5
  FIXED_COST_TYPES = [ 8, 9 ].freeze
  DEFAULT_VAT_RATE = 20
  DEFAULT_MINIMUM_CHARGE = 75
  PAYMENT_REQUIRED_TYPES = [ NORMAL, MONTHLY ].freeze
  AMOUNT_LABELS = { CREDIT_NOTE => "Amount credited", COMBINED => "Amount carried over",
                    MONTHLY_CREDIT_NOTE => "Amount credited" }.freeze

  Item = Struct.new(:matrix, :description, :quantity, :price, :premium_percent, :fixed, keyword_init: true) do
    def total = quantity * price
  end
  Reference = Struct.new(:jobissue_id, :job_label, :lab, :purchase_order, :customer_reference, :project_site,
                         :quote_id, :quote_label, keyword_init: true)
  Related = Struct.new(:invoice, :label, :type_name, :value, keyword_init: true)
  Totals = Struct.new(:analysis, :premium, :premium_percent, :fixed, :subtotal, :minimum, :net, :vat_rate, :vat,
                      :payable, keyword_init: true)
  MonthlyJob = Struct.new(:reference, :invoice, :value, :premium, :minimum_applied, keyword_init: true)

  ITEM_SQL = <<~SQL.squish.freeze
    SELECT ii.invitem_count AS quantity, ROUND(ii.value, 2) AS price, m.matrix_id, m.matrix_name,
           CASE WHEN tn.full_test_name = 'Group Placeholder' THEN qg.group_name ELSE tn.full_test_name END AS description,
           CASE WHEN tn.full_test_name = 'Group Placeholder' THEN 'Group' ELSE te.short_technique_name END AS technique,
           tn.test_type_test_type_id AS test_type, ii.invoice_invoice_id AS invoice_id
      FROM sal.invoice_items ii
      JOIN sal.tests_and_names tan ON tan.test_and_name_id = ii.testnname_test_and_name_id
      JOIN sal.testnames tn ON tn.testname_id = tan.testname_testname_id
      JOIN sal.tests t ON t.test_id = tan.test_test_id
      JOIN sal.matrix m ON m.matrix_id = t.matrix_matrix_id
      JOIN sal.techniques te ON te.techniqueid = t.technique_techniqueid
      LEFT JOIN sal.quote_items qi ON qi.item_id = ii.quoteitem_item_id
      LEFT JOIN sal.quotegroup qg ON qg.quotegroup_id = qi.quotegroup_quotegroup_id
     WHERE ii.expired = 0 AND ii.invoice_invoice_id IN (?)
     ORDER BY m.matrix_name, technique, description
  SQL

  REFERENCE_SQL = <<~SQL.squish.freeze
    SELECT ji.jobissue_id, ji.job_job_id, ji.issue_number, ji.customer_purchase_order, ji.customer_reference,
           ji.project_site, b.name AS lab, j.quote_quote_id, a.attempt_id, a.issue_number AS quote_issue
      FROM sal.invoices_to_jobs ij
      JOIN sal.jobissue ji ON ji.jobissue_id = ij.jobissue_jobissue_id
      JOIN sal.jobs j ON j.job_id = ji.job_job_id
      JOIN sal.quotes q ON q.quote_id = j.quote_quote_id
      JOIN sal.attempts a ON a.attempt_id = q.current_attempt
      LEFT JOIN sal.company_branches b ON b.branch_id = ji.com_branch_id
     WHERE ij.expired = 0 AND ij.invoice_invoice_id = ?
     ORDER BY ji.job_job_id
  SQL

  SAMPLE_SQL = <<~SQL.squish.freeze
    SELECT DISTINCT s.sample_id, ji.job_job_id, s.sample_number, s.customer_ref, ii.invoice_invoice_id AS invoice_id,
           NULLIF(TRIM(ji.customer_purchase_order), '') AS purchase_order, ii.value AS price,
           CASE WHEN tn.full_test_name = 'Group Placeholder' THEN qg.group_name ELSE tn.short_test_name END AS description,
           CASE WHEN tn.full_test_name = 'Group Placeholder' THEN 0 ELSE tn.test_type_test_type_id END AS test_type
      FROM sal.invoice_items ii
      JOIN sal.quote_items qi ON qi.item_id = ii.quoteitem_item_id AND qi.expired = 0
      JOIN sal.tests_on_samples tos ON tos.quoteitem_item_id = qi.item_id AND tos.expired = 0
      JOIN sal.samples s ON s.sample_id = tos.sample_sample_id AND s.expired = 0
      JOIN sal.sample_issue si ON si.sample_sample_id = s.sample_id AND si.expired = 0
      JOIN sal.jobissue ji ON ji.jobissue_id = si.jobissue_jobissue_id
      JOIN sal.invoices_to_jobs ij ON ij.jobissue_jobissue_id = ji.jobissue_id AND ij.expired = 0
                                  AND ij.invoice_invoice_id = ii.invoice_invoice_id
      JOIN sal.tests_and_names tan ON tan.test_and_name_id = qi.testnname_test_and_name_id
      JOIN sal.testnames tn ON tn.testname_id = tan.testname_testname_id
      LEFT JOIN sal.quotegroup qg ON qg.quotegroup_id = qi.quotegroup_quotegroup_id
     WHERE ii.expired = 0 AND ii.invitem_count > 0 AND ii.value > 0 AND ii.invoice_invoice_id IN (?)
     ORDER BY ji.job_job_id, s.sample_number, description
  SQL

  SampleLine = Struct.new(:description, :value, :premium, keyword_init: true)
  SampleSummary = Struct.new(:label, :customer_ref, :purchase_order, :attributes, :lines, keyword_init: true) do
    def total = lines.sum { |line| line.value + line.premium }
  end

  def self.number_for(invoice)
    prefix = invoice.invoice_prefix.to_s.strip.delete_prefix("-").delete_suffix("-").presence
    postfix = invoice.invoice_postfix.to_s.strip.delete_prefix("-").delete_suffix("-").presence
    [ prefix, invoice.invoice_number&.to_i, postfix ].compact.join("-")
  end

  attr_reader :invoice

  def initialize(invoice)
    @invoice = invoice
  end

  def number = self.class.number_for(invoice)

  def type_id = invoice.invtype_invoice_type_id.to_i

  def type_name = type_names.fetch(type_id, "Invoice")

  def monthly? = type_id == MONTHLY

  def credit? = [ CREDIT_NOTE, MONTHLY_CREDIT_NOTE ].include?(type_id)

  def payment_required? = PAYMENT_REQUIRED_TYPES.include?(type_id)

  def amount_label = AMOUNT_LABELS.fetch(type_id, "Amount payable")

  def date = invoice.when_invoiced

  def state_name = connection.select_value(sanitize("SELECT state_name FROM sal.job_state_names WHERE state_id = ?", invoice.jsn_state_id))

  def cancelled? = state_name == "Cancelled"

  def working_days = invoice.working_days&.to_i

  def delivery
    @delivery ||= connection.select_one(sanitize(<<~SQL.squish, invoice.invoice_id))
      SELECT when_requested, when_delivered, email_address FROM sal.invoice_delivery
       WHERE invoice_invoice_id = ? AND cancelled = 0 ORDER BY delivery_id DESC LIMIT 1
    SQL
  end

  def currency
    @currency ||= begin
      string = connection.select_value(sanitize("SELECT currency_string FROM sal.currencies WHERE currency_id = ?", invoice.invoice_currency_id))
      Nokogiri::HTML.fragment(string.to_s).text.presence
    end
  end

  def parent
    @parent ||= invoice.invoice_invoice_id && Sal::Invoice.find_by(invoice_id: invoice.invoice_invoice_id)
  end

  def parent_label = parent && self.class.number_for(parent)

  # Credit notes raised against this invoice.
  def credit_notes
    @credit_notes ||= Sal::Invoice.where(invoice_invoice_id: invoice.invoice_id, invtype_invoice_type_id: CREDIT_NOTE)
                                  .order(:invoice_number).map do |credit|
      Related.new(invoice: credit, label: self.class.number_for(credit), type_name: type_names[CREDIT_NOTE],
                  value: credit.invoiced_value)
    end
  end

  # Combined invoices rolled up into this monthly invoice, including those for jobs that are not imported.
  def child_invoices
    @child_invoices ||= Sal::Invoice.where(invoice_invoice_id: invoice.invoice_id, invtype_invoice_type_id: COMBINED).order(:invoice_number).to_a
  end

  def send_to = contact(invoice.send_invoice_to || invoice.cntct_contact_id)

  def invoice_to = contact(invoice.cntct_contact_id)

  def issuer = contact(invoice.invoicecontact)

  def vat_text
    connection.select_value(sanitize(<<~SQL.squish, invoice.cntct_contact_id))
      SELECT NULLIF(TRIM(b.vat_text), '') FROM sal.contacts c JOIN sal.company_branches b ON b.branch_id = c.com_branch_id WHERE c.contact_id = ?
    SQL
  end

  def references
    @references ||= connection.select_all(sanitize(REFERENCE_SQL, invoice.invoice_id)).map do |row|
      Reference.new(jobissue_id: row["jobissue_id"].to_i, job_label: "#{row['job_job_id'].to_i}-#{row['issue_number'].to_i}",
                    lab: row["lab"], purchase_order: row["customer_purchase_order"].presence,
                    customer_reference: row["customer_reference"].presence, project_site: row["project_site"].presence,
                    quote_id: row["attempt_id"].to_i, quote_label: "#{row['quote_quote_id'].to_i}-#{row['quote_issue'].to_i}")
    end
  end

  def items
    @items ||= load_items([ invoice.invoice_id ]).map do |row|
      Item.new(matrix: row["matrix_name"], description: row["description"], quantity: row["quantity"],
               price: row["price"], fixed: FIXED_COST_TYPES.include?(row["test_type"]&.to_i))
    end
  end

  def has_items? = items.any?

  def totals
    @totals ||= begin
      analysis = items.reject(&:fixed).sum(&:total)
      fixed = items.select(&:fixed).sum(&:total)
      premium = invoice.invoiced_premium || 0
      percent = analysis.zero? ? 0 : (premium * 100 / analysis).round(1)
      sub = fixed + analysis + premium
      minimum = invoice.minimum_charge.to_d.zero? ? DEFAULT_MINIMUM_CHARGE : invoice.minimum_charge
      applied = sub < minimum && !credit?
      net = applied ? minimum : sub
      rate = invoice.vat_rate || DEFAULT_VAT_RATE
      vat = net * rate / 100
      Totals.new(analysis: analysis, premium: premium, premium_percent: percent, fixed: fixed,
                 subtotal: (sub if applied), minimum: (minimum if applied), net: net, vat_rate: rate, vat: vat,
                 payable: net + vat)
    end
  end

  # Monthly invoices: lines from every imported combined invoice, merged by matrix, description and price.
  def monthly_items
    @monthly_items ||= begin
      premiums = child_invoices.to_h { |child| [ child.invoice_id.to_i, child_premium_percent(child) ] }
      rows = load_items(child_invoices.map(&:invoice_id))
      rows.group_by { |row| [ row["matrix_name"], row["description"], row["price"], premiums[row["invoice_id"].to_i] ] }
          .map do |(matrix, description, price, percent), group|
        Item.new(matrix: matrix, description: description, price: price, premium_percent: percent,
                 quantity: group.sum { |row| row["quantity"] })
      end.sort_by { |item| [ item.matrix.to_s, item.description.to_s ] }
    end
  end

  def monthly_item_total = monthly_items.sum { |item| item.total * (1 + (item.premium_percent.to_d / 100)) }

  def monthly_jobs
    @monthly_jobs ||= begin
      links = Sal::InvoiceToJob.where(invoice_invoice_id: invoice.invoice_id, expired: 0).where.not(associated_invoice: nil)
      children = child_invoices.index_by { |child| child.invoice_id.to_i }
      links.filter_map do |link|
        child = children[link.associated_invoice.to_i] or next
        reference = references_for(link.jobissue_jobissue_id, child)
        applied = child.invoiced_value + child.invoiced_premium < child.minimum_charge.to_d
        MonthlyJob.new(reference: reference, invoice: child, minimum_applied: applied,
                       value: applied ? child.minimum_charge : child.invoiced_value,
                       premium: applied ? 0 : child.invoiced_premium)
      end.sort_by { |job| job.reference&.job_label.to_s.to_i }
    end
  end

  def monthly_not_imported = child_invoices.size - monthly_jobs.size

  def monthly_totals
    @monthly_totals ||= begin
      net = invoice.invoiced_value + invoice.invoiced_premium
      rate = invoice.vat_rate || DEFAULT_VAT_RATE
      vat = net * rate / 100
      { net: net, vat_rate: rate, vat: vat, payable: net + vat }
    end
  end

  # The original "Sample Summary": each sample with the invoiced tests, value and premium.
  # Monthly invoices read the combined children, each with its own premium percentage.
  def sample_summary
    @sample_summary ||= begin
      ids = monthly? ? child_invoices.map(&:invoice_id) : [ invoice.invoice_id ]
      rows = ids.empty? ? [] : connection.select_all(sanitize(SAMPLE_SQL, ids.map(&:to_i))).to_a
      percents = monthly? ? child_invoices.to_h { |child| [ child.invoice_id.to_i, child_premium_percent(child) ] } : {}
      details = JobSampleDetails.new(rows.map { |row| row["sample_id"] }).rows
      rows.group_by { |row| [ row["job_job_id"].to_i, row["sample_number"].to_f, row["sample_id"].to_i, row["purchase_order"] ] }
          .map { |(job, number, sample_id, po), group| build_sample(job, number, sample_id, po, group, details[sample_id], percents) }
    end
  end

  # The scanned PDF is stored under the invoice_id (not the invoice number).
  def pdf_path = self.class.pdf_path(invoice.invoice_id.to_i)

  def self.pdf_path(invoice_id)
    Pathname.new(ENV.fetch("SGS_INVOICE_SCANS_ROOT") { File.join(Rails.configuration.x.documents_root, "Invoices") }).join((invoice_id / 10_000 * 10_000).to_s, (invoice_id / 100 * 100).to_s, "#{invoice_id}.pdf")
  end

  private

  def load_items(invoice_ids)
    return [] if invoice_ids.empty?

    connection.select_all(sanitize(ITEM_SQL, invoice_ids.map(&:to_i))).to_a
  end

  def build_sample(job, number, _sample_id, purchase_order, group, detail, percents)
    lines = group.map do |row|
      percent = monthly? ? percents[row["invoice_id"].to_i] : (FIXED_COST_TYPES.include?(row["test_type"].to_i) ? 0 : totals.premium_percent)
      SampleLine.new(description: row["description"], value: row["price"], premium: row["price"] * percent.to_d / 100)
    end
    SampleSummary.new(label: format("J%d-%03d", job, number.to_i), customer_ref: group.first["customer_ref"].presence,
                      purchase_order: purchase_order, attributes: detail&.attributes || {}, lines: lines)
  end

  def child_premium_percent(child)
    child.invoiced_value.to_d.zero? ? 0 : (child.invoiced_premium * 100 / child.invoiced_value).round(1)
  end

  def references_for(jobissue_id, child)
    @child_references ||= {}
    @child_references[child.invoice_id.to_i] ||= connection.select_all(sanitize(REFERENCE_SQL, child.invoice_id)).map do |row|
      Reference.new(jobissue_id: row["jobissue_id"].to_i, job_label: "#{row['job_job_id'].to_i}-#{row['issue_number'].to_i}",
                    purchase_order: row["customer_purchase_order"].presence, customer_reference: row["customer_reference"].presence,
                    project_site: row["project_site"].presence)
    end
    @child_references[child.invoice_id.to_i].find { |ref| ref.jobissue_id == jobissue_id.to_i }
  end

  def contact(id)
    return unless id

    row = connection.select_one(sanitize(JobHeader::CONTACT_SQL, [ id.to_i ])) or return
    clean = ->(value) { value.to_s.gsub(/[^0-9()+ ]/, "").strip.presence }
    JobHeader::Contact.new(name: row["name"], company: row["company"], address: row["address"], tel: clean.(row["phone"]),
                           fax: clean.(row["fax"]), email: row["email"].presence)
  end

  def type_names
    @type_names ||= connection.select_rows("SELECT invoice_type_id, name FROM sal.invoice_types").to_h { |id, name| [ id.to_i, name ] }
  end

  def connection = Sal::Invoice.connection

  def sanitize(sql, *binds) = Sal::Invoice.sanitize_sql([ sql, *binds ])
end
