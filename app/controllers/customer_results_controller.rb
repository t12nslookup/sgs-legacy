class CustomerResultsController < ApplicationController
  FILTERS = %i[branch date_type from_date to_date job_number test_name product_name testing_template result_type retest_id page].freeze

  def index
    @customer = ArchiveCustomer.find(params[:id])
    @imported = ResultSearchImport.exists?
    validate_filter_shapes!
    filters = params.permit(*FILTERS, attribute_filters: {}).to_h
    @search = OnlineResultsSearch.new(@customer, filters)
    @branches = @search.branch_options
    @attribute_options = @search.attribute_options
    @search.search
  end

  private

  def validate_filter_shapes!
    if FILTERS.any? { |key| params.key?(key) && !params[key].is_a?(String) }
      raise ActionController::BadRequest, "Search filters must be scalar values"
    end
    attributes = params[:attribute_filters]
    return if attributes.nil? || (attributes.is_a?(ActionController::Parameters) &&
      attributes.values.all? { |value| value.is_a?(String) })

    raise ActionController::BadRequest, "Sample attribute filters must be scalar values"
  end
end
