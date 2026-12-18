# Header details of a job sheet, rebuilt from the imported source tables as the original
# job page displayed them: addressees, current stage, dates, credit warning, receipts and notes.
class JobHeader
  Contact = Struct.new(:role, :name, :company, :address, :tel, :fax, :email, keyword_init: true)

  CONTACT_SQL = <<~SQL.squish.freeze
    SELECT c.contact_id, p.name_string AS name, co.name AS company,
           CONCAT_WS(', ', NULLIF(TRIM(BOTH ',.;: ' FROM b.address), ''), NULLIF(TRIM(BOTH ',.;: ' FROM b.postcode), '')) AS address,
           COALESCE(NULLIF(c.phone, ''), b.phone) AS phone, COALESCE(NULLIF(c.fax, ''), b.fax) AS fax,
           COALESCE(NULLIF(c.email, ''), b.branch_email) AS email
      FROM sal.contacts c
      JOIN sal.people p ON p.person_id = c.person_person_id
      JOIN sal.company_branches b ON b.branch_id = c.com_branch_id
      JOIN sal.companies co ON co.company_id = b.cmpny_company_id
     WHERE c.contact_id IN (?)
  SQL

  STATE_SQL = <<~SQL.squish.freeze
    SELECT n.state_name, n.state_group FROM sal.jobissue ji
      JOIN sal.job_state s ON s.state_id = ji.current_state
      JOIN sal.job_state_names n ON n.state_id = s.current_state
     WHERE ji.jobissue_id = ?
  SQL

  LAB_SQL = <<~SQL.squish.freeze
    SELECT CONCAT(co.short_name, ' (', b.name, ')') FROM sal.jobissue ji
      JOIN sal.company_branches b ON b.branch_id = ji.com_branch_id
      JOIN sal.companies co ON co.company_id = b.cmpny_company_id
     WHERE ji.jobissue_id = ?
  SQL

  CREDIT_SQL = <<~SQL.squish.freeze
    SELECT cs.credit_check_status FROM sal.jobissue ji
      JOIN sal.jobs j ON j.job_id = ji.job_job_id
      JOIN sal.quotes q ON q.quote_id = j.quote_quote_id
      JOIN sal.contacts c ON c.contact_id = q.contact_view_id
      JOIN sal.company_branches b ON b.branch_id = c.com_branch_id
      JOIN sal.companies co ON co.company_id = b.cmpny_company_id
      JOIN sal.credit_check_status cs ON cs.credit_check_status_id = co.credit_check_status_id
     WHERE ji.jobissue_id = ? AND cs.expired = 0 AND cs.credit_warn = 1
  SQL

  def initialize(issue)
    @issue = issue
    @job = issue.job
  end

  def lab = connection.select_value(sanitize(LAB_SQL, @issue.id))

  def state = connection.select_one(sanitize(STATE_SQL, @issue.id))

  def credit_warning = connection.select_value(sanitize(CREDIT_SQL, @issue.id))

  def priority = @job.priority

  # The quote issue the original page links to: the quote's current attempt.
  def quote_label
    attempt = Sal::Attempt.find_by(attempt_id: @job.quote.current_attempt)
    attempt && [ attempt.attempt_id.to_i, "Q#{@job.quote_quote_id.to_i}-#{attempt.issue_number.to_i}" ]
  end

  def received_on
    dates = [ @issue.date_logged_in, receipts.map(&:date_received).min ].compact
    dates.min
  end

  def receipts
    @receipts ||= Sal::Receipt.joins("JOIN sal.receipts_to_jobs rj ON rj.receive_recieve_id = sal.receipts.recieve_id")
                              .where("rj.job_job_id = ? AND rj.expired = 0", @job.job_id).order(:date_received, :recieve_id).to_a
  end

  # Report-to and invoice-to addressees, following the original fall-back rules.
  def contacts
    @contacts ||= begin
      quote = @job.quote
      report_id = (@job.report_to || quote.contact_view_id).to_i
      invoice_id = @job.invoice_to&.to_i
      wanted = { "Report for" => report_id, "Dispatch report to" => @job.dispatch_report_to&.to_i,
                 "Invoice for" => invoice_id, "Dispatch invoice to" => @job.dispatch_invoice_to&.to_i }
      wanted.delete("Invoice for") if invoice_id == report_id
      wanted["Dispatch report to"] = nil if wanted["Dispatch report to"] == report_id
      wanted["Dispatch invoice to"] = nil if wanted["Dispatch invoice to"] == (invoice_id || report_id)
      rows = connection.select_all(sanitize(CONTACT_SQL, wanted.values.compact.uniq)).index_by { |row| row["contact_id"].to_i }
      wanted.filter_map { |role, id| rows[id] && contact(role, rows[id]) }
    end
  end

  def correspondence
    @correspondence ||= Sal::CorrespondenceNote.for_job_issue(@issue.id).to_a
  end

  private

  def contact(role, row)
    Contact.new(role: role, name: row["name"], company: row["company"], address: row["address"],
                tel: clean_phone(row["phone"]), fax: clean_phone(row["fax"]), email: row["email"].presence)
  end

  def clean_phone(value) = value.to_s.gsub(/[^0-9()+ ]/, "").strip.presence

  def connection = Sal::Job.connection

  def sanitize(sql, *binds) = Sal::Job.sanitize_sql([ sql, *binds ])
end
