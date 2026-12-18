class JobsController < ApplicationController
  def index
    @jobs = JobSnapshot.order(id: :desc)
  end

  def show
    load_job(source_details: true)
    components = @job.job_analysis_components.includes(SourceAnalysis::PRELOAD).to_a
    @component_groups = components.group_by(&:quote_item_id)
    analyses = @samples.flat_map(&:job_sample_tests).reject(&:group_placeholder?) + components
    @missing_source_definitions = analyses.count { |analysis| analysis.source_test_and_name.nil? }
    @component_parents = @samples.flat_map(&:job_sample_tests)
      .select { |test| test.group_placeholder? || test.suite_id.present? }
      .uniq(&:quote_item_id).sort_by { |test| test.analysis.to_s }
    @header = JobHeader.new(@job.source_issue) if @job.source_issue
    @sample_details = JobSampleDetails.new(@samples.map(&:source_sample_id))
    @job_tests = job_tests
  end

  def contract_review
    load_job
    @tests = @samples.flat_map(&:job_sample_tests).uniq(&:quote_item_id)
      .sort_by { |test| [ test.matrix_name.to_s, test.analysis.to_s, test.quote_item_id || 0 ] }
  end

  def microbiology_review
    load_job
    @style = params.fetch(:style, "matrix")
    raise ActionController::BadRequest, "Unknown microbiology review style" unless %w[matrix plate].include?(@style)

    @review = MicrobiologyReview.new(@job.source_issue) if @job.source_issue && MicroReviewImport.exists?(job_id: @job.job_id)
  end

  private

  # One row per quoted analysis on the job, with the samples it applies to.
  def job_tests
    @samples.flat_map { |sample| sample.job_sample_tests.map { |test| [ test, sample.number ] } }
      .group_by { |test, _| test.quote_item_id || test.id }
      .map { |_, pairs| [ pairs.first.first, pairs.map(&:last).uniq.sort ] }
      .sort_by { |test, _| [ test.matrix_name.to_s, test.analysis.to_s ] }
  end

  def load_job(source_details: false)
    @job = JobSnapshot.includes(:source_issue).find(params[:id])
    @job_details = @job.source_issue || @job
    tests = source_details ? { job_sample_tests: SourceAnalysis::PRELOAD } : :job_sample_tests
    @samples = @job.job_samples.includes(:source_sample, tests).order(:sample_number, :id).to_a
    @samples.sort_by! { |sample| [ sample.number, sample.id ] }
    @missing_source_samples = @samples.count { |sample| sample.source_sample.nil? }
    @linked_quotes = @job.quote_id ? QuoteSnapshot.where(quote_id: @job.quote_id).order(:issue_number, :id) : QuoteSnapshot.none
  end
end
