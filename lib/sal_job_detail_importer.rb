require_relative "sal_selection_importer"

# Adds the header, state, correspondence and contact details for jobs whose core
# rows were already imported by SalJobSourceImporter. Rows that changed in Oracle are updated.
class SalJobDetailImporter < SalSelectionImporter
  KIND = "job".freeze
  ROOT_TABLE = "JOBS".freeze
  ROOT_ID_COLUMN = "job_id".freeze

  ANY_SELECTED_JOB = "EXISTS (SELECT 1 FROM sal.jobs j WHERE j.job_id IN (%1$s))".freeze
  ISSUE_IDS = "SELECT ji.jobissue_id FROM sal.jobissue ji WHERE ji.job_job_id IN (%1$s)".freeze
  SAMPLE_IDS = <<~SQL.squish.freeze
    SELECT si.sample_sample_id FROM sal.sample_issue si WHERE si.jobissue_jobissue_id IN (#{ISSUE_IDS})
  SQL
  CONTACT_IDS = <<~SQL.squish.freeze
    SELECT j.report_to FROM sal.jobs j WHERE j.job_id IN (%1$s)
    UNION SELECT j.invoice_to FROM sal.jobs j WHERE j.job_id IN (%1$s)
    UNION SELECT j.dispatch_report_to FROM sal.jobs j WHERE j.job_id IN (%1$s)
    UNION SELECT j.dispatch_invoice_to FROM sal.jobs j WHERE j.job_id IN (%1$s)
    UNION SELECT q.cntct_contact_id FROM sal.jobs j JOIN sal.quotes q ON q.quote_id = j.quote_quote_id WHERE j.job_id IN (%1$s)
    UNION SELECT q.contact_view_id FROM sal.jobs j JOIN sal.quotes q ON q.quote_id = j.quote_quote_id WHERE j.job_id IN (%1$s)
  SQL
  BRANCH_IDS = <<~SQL.squish.freeze
    SELECT c.com_branch_id FROM sal.contacts c WHERE c.contact_id IN (#{CONTACT_IDS})
    UNION SELECT ji.com_branch_id FROM sal.jobissue ji WHERE ji.job_job_id IN (%1$s)
  SQL
  CORRESPONDENCE_IDS = <<~SQL.squish.freeze
    SELECT j2c.correspondence_id FROM sal.jobissue_to_correspondence j2c WHERE j2c.jobissue_jobissue_id IN (#{ISSUE_IDS})
    UNION SELECT s2c.correspondence_id FROM sal.sample_to_correspondence s2c WHERE s2c.sample_sample_id IN (#{SAMPLE_IDS})
  SQL
  NOTE_IDS = "SELECT n.note_id FROM sal.correspondence_note n WHERE n.correspondence_id IN (#{CORRESPONDENCE_IDS})".freeze

  QUERIES = {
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
    "CREDIT_CHECK_STATUS" => "SELECT s.* FROM sal.credit_check_status s WHERE #{ANY_SELECTED_JOB}",
    "JOB_STATE_NAMES" => "SELECT s.* FROM sal.job_state_names s WHERE #{ANY_SELECTED_JOB}",
    "SAMPLE_STORAGE" => "SELECT s.* FROM sal.sample_storage s WHERE #{ANY_SELECTED_JOB}",
    "JOB_STATE" => "SELECT s.* FROM sal.job_state s WHERE s.jobissue_jobissue_id IN (#{ISSUE_IDS})",
    "CORRESPONDENCE" => "SELECT c.* FROM sal.correspondence c WHERE c.correspondence_id IN (#{CORRESPONDENCE_IDS})",
    "CORRESPONDENCE_NOTE" => "SELECT n.* FROM sal.correspondence_note n WHERE n.note_id IN (#{NOTE_IDS})",
    "CORRESPONDENCE_STATE" => "SELECT s.* FROM sal.correspondence_state s WHERE s.correspondence_note_id IN (#{NOTE_IDS})",
    "CORRESPONDENCE_STATE_NAMES" => "SELECT s.* FROM sal.correspondence_state_names s WHERE #{ANY_SELECTED_JOB}",
    "JOBISSUE_TO_CORRESPONDENCE" => "SELECT j.* FROM sal.jobissue_to_correspondence j WHERE j.jobissue_jobissue_id IN (#{ISSUE_IDS})",
    "SAMPLE_TO_CORRESPONDENCE" => "SELECT s.* FROM sal.sample_to_correspondence s WHERE s.sample_sample_id IN (#{SAMPLE_IDS})"
  }.freeze

  def import!(job_ids)
    super(job_ids, append: true)
  end

  private

  def update_existing?
    true
  end
end
