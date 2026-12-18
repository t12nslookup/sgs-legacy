require_relative "sal_reference_importer"

class SalMicroReferenceImporter < SalReferenceImporter
  TABLES = %w[BARCODEFIELD SAMPLE_CLASSIFICATION SAMPLE_TYPES EXTRACTION_TECHNIQUES TEST_ON_SAMPLE_TYPE].freeze
  CONSTRAINTS = {
    "sal.samples" => %w[sample_sampleclas_fk sample_sampleclas_fk2 sample_sampletype_fk sample_extraction_fk],
    "sal.tests_on_samples" => %w[sys_c0078621]
  }.freeze

  private

  def validate_import!
    CONSTRAINTS.each do |table, names|
      names.each { |name| @connection.execute("ALTER TABLE #{table} VALIDATE CONSTRAINT #{name}") }
    end
  end
end
