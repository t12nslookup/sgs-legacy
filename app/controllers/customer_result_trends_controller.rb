require "csv"

class CustomerResultTrendsController < ApplicationController
  FILTERS = %i[job_reference sample_reference determinand matrix from_date to_date exclude_samples
               extra_details sort_by_date statistics show_non_detects report_style].freeze

  def index
    @customer = ArchiveCustomer.find(params[:id])
    validate_filter_shapes!
    filters = params.permit(*FILTERS, trigger_set_ids: [], attribute_filters: {}).to_h
    @search = ResultsTrendsSearch.new(@customer, filters)
    @imported = ActiveRecord::Base.connection.select_value("SELECT EXISTS (SELECT 1 FROM public.results_trends_imports)")
    @attribute_options = @search.attribute_options
    @searched = params[:search].present?
    return unless @searched && @imported && @search.search
    return unless params[:export] == "csv"

    csv = CSV.generate do |output|
      @search.tables.each do |table|
        output << [ csv_value(table.label) ]
        table.grid(@search).each { |row| output << row.map { |value| csv_value(value) } }
        output << []
      end
    end
    send_data csv, filename: "result-trends.csv", type: "text/csv; charset=utf-8", disposition: "attachment"
  end

  private

  def validate_filter_shapes!
    if (FILTERS + [ :search, :export ]).any? { |key| params.key?(key) && !params[key].is_a?(String) }
      raise ActionController::BadRequest, "Search filters must be scalar values"
    end
    raise ActionController::BadRequest, "Invalid export format" if params[:export].present? && params[:export] != "csv"
    if params.key?(:trigger_set_ids) && !(params[:trigger_set_ids].is_a?(Array) && params[:trigger_set_ids].all? { |id| id.is_a?(String) })
      raise ActionController::BadRequest, "Trigger sets must be a list of IDs"
    end

    attributes = params[:attribute_filters]
    return if attributes.nil? || (attributes.is_a?(ActionController::Parameters) &&
      attributes.values.all? { |value| value.is_a?(String) })

    raise ActionController::BadRequest, "Sample attribute filters must be scalar values"
  end

  def csv_value(value)
    return value unless value.is_a?(String) && value.match?(/\A[\s]*[=+\-@]/)

    "'#{value}"
  end
end
