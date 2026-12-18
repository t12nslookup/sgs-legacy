require_relative "sal_selection_importer"
require_relative "sal_job_source_importer"

class SalMicroReviewImporter < SalSelectionImporter
  KIND = "job".freeze
  ROOT_TABLE = "JOBS".freeze
  ROOT_ID_COLUMN = "job_id".freeze
  QUERIES = {
    "RECEIPTS" => <<~SQL.squish,
      SELECT r.* FROM sal.receipts r
      WHERE EXISTS (SELECT 1 FROM sal.receipts_to_jobs l
                    WHERE l.receive_recieve_id = r.recieve_id AND l.job_job_id IN (%s))
    SQL
    "RECEIPTS_TO_JOBS" => "SELECT l.* FROM sal.receipts_to_jobs l WHERE l.job_job_id IN (%s)",
    "SAMPLEATTRIBUTE" => <<~SQL.squish
      SELECT a.* FROM sal.sampleattribute a
      WHERE a.sample_sample_id IN (#{SalJobSourceImporter::SAMPLE_IDS})
    SQL
  }.freeze

  private

  def validate_source_selection!(ids)
    bind_names = ids.each_index.map { |index| ":id#{index}" }
    cursor = @oracle.parse("SELECT COUNT(*) FROM sal.jobs WHERE job_id IN (#{bind_names.join(', ')})")
    ids.each_with_index { |id, index| cursor.bind_param(bind_names[index], id) }
    cursor.exec
    raise "Not all selected jobs were found in Oracle" unless cursor.fetch.first.to_i == ids.length
  ensure
    cursor&.close
  end

  def after_import!(ids)
    values = ids.map { |id| "(#{id}, CURRENT_TIMESTAMP)" }.join(", ")
    @connection.execute("INSERT INTO public.micro_review_imports (job_id, extracted_at) VALUES #{values}")
  end
end
