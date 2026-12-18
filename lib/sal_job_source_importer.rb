require_relative "sal_selection_importer"

class SalJobSourceImporter < SalSelectionImporter
  KIND = "job".freeze
  ROOT_TABLE = "JOBS".freeze
  ROOT_ID_COLUMN = "job_id".freeze
  SAMPLE_IDS = <<~SQL.squish.freeze
    SELECT sample.sample_id FROM sal.samples sample
    START WITH sample.sample_id IN (
      SELECT si.sample_sample_id FROM sal.sample_issue si
      JOIN sal.jobissue ji ON ji.jobissue_id = si.jobissue_jobissue_id
      WHERE ji.job_job_id IN (%s)
    )
    CONNECT BY NOCYCLE PRIOR sample.sample_sample_id = sample.sample_id
                    OR PRIOR sample.leachate_parent = sample.sample_id
                    OR PRIOR sample.sample_view_id = sample.sample_id
  SQL

  QUERIES = {
    "JOBS" => "SELECT j.* FROM sal.jobs j WHERE j.job_id IN (%s)",
    "JOBISSUE" => "SELECT ji.* FROM sal.jobissue ji WHERE ji.job_job_id IN (%s)",
    "SAMPLES" => "SELECT sample.* FROM sal.samples sample WHERE sample.sample_id IN (#{SAMPLE_IDS})",
    "SAMPLE_ISSUE" => <<~SQL.squish,
      SELECT si.* FROM sal.sample_issue si
      WHERE EXISTS (SELECT 1 FROM sal.jobissue ji
                    WHERE ji.jobissue_id = si.jobissue_jobissue_id AND ji.job_job_id IN (%s))
    SQL
    "TESTS_ON_SAMPLES" => "SELECT tos.* FROM sal.tests_on_samples tos WHERE tos.sample_sample_id IN (#{SAMPLE_IDS})"
  }.freeze
end
