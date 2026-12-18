class QuotesController < ApplicationController
  def index
    @quotes = QuoteSnapshot.order(id: :desc)
  end

  def show
    @quote = QuoteSnapshot.includes(:quote_turnarounds, :source_attempt).find(params[:attempt_id])
    @quote_content = @quote.source_attempt || @quote
    @groups = @quote.quote_groups.includes(:quote_price_breaks, quote_items: SourceAnalysis::PRELOAD)
                    .order(:matrix_name, :sort_order, :id).to_a
    @groups_by_id = @groups.index_by(&:id)
    @children_by_parent = @groups.group_by(&:parent_group_id)
    @matrix_sections = @groups.reject { |group| group.parent_group_id && @groups_by_id.key?(group.parent_group_id) }
                              .group_by(&:matrix_name)
    @missing_source_definitions = @groups.flat_map(&:quote_items).count { |item| item.source_test_and_name.nil? }
    if @quote.pricing_imported?
      source_pricing = QuoteSourcePricing.new(@quote.source_attempt, @groups)
      @pricing = source_pricing.build
      @pricing_source_issue = source_pricing.reason
      @source_prices = @pricing.present?
      @pricing ||= QuotePricing.new(@groups)
    end
    @price_content = @source_prices ? @quote.source_attempt : @quote
    @turnarounds = if @source_prices
      @quote.source_attempt.turn_arounds.includes(:standard_turn_around).where(expired: 0)
            .map(&:standard_turn_around).sort_by { |turnaround| -turnaround.turnaround_days }
    else
      @quote.quote_turnarounds
    end
    @symbols = quote_symbols
    @history = quote_history
    @correspondence = Sal::CorrespondenceNote.for_attempt(@quote.id).to_a
    @locations = QuoteLocations.new(@groups.flat_map(&:quote_items)).call
    @linked_jobs = JobSnapshot.where(quote_id: @quote.quote_id).order(:job_id, :issue_number)
  end

  private

  def quote_symbols
    items = @groups.flat_map(&:quote_items)
    accreditation_codes = items.filter_map { |item| item.analysis_definition.accreditation_reportcode.presence }.uniq
    descriptions = Sal::Accreditation.where(reportcode: accreditation_codes).pluck(:reportcode, :description).to_h
    symbols = accreditation_codes.index_with { |code| descriptions[code] }
    subcontract_codes = items.filter_map { |item| item.subcontract_reportcode.presence }.uniq
    subcontract_descriptions = Sal::SubcontractType.where(reportcode: subcontract_codes).pluck(:reportcode, :description).to_h
    subcontract_codes.each { |code| symbols[code] ||= subcontract_descriptions[code]&.sub(" was ", " will be ") }
    symbols.sort.to_h
  end

  def quote_history
    links = Sal::AttemptHistory.where("parent_attempt = :id OR child_attempt = :id", id: @quote.id).to_a
    entries = {
      "This quote supercedes" => links.select { |link| link.child_attempt == @quote.id && link.supercedes == 1 }.map(&:parent_attempt).max,
      "This quote is based on" => links.select { |link| link.child_attempt == @quote.id && link.supercedes.zero? }.map(&:parent_attempt).min,
      "This quote is superceded by" => links.select { |link| link.parent_attempt == @quote.id && link.supercedes == 1 }.map(&:child_attempt).min
    }.compact
    labels = Sal::AttemptLabel.where(attempt_id: entries.values).index_by { |label| label.attempt_id.to_i }
    archived = QuoteSnapshot.where(id: entries.values).pluck(:id)
    entries.map { |title, id| { title: title, id: id.to_i, label: labels[id.to_i]&.quote_number, archived: archived.include?(id.to_i) } }
  end
end
