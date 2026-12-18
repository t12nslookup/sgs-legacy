class CustomersController < ApplicationController
  PAGE_SIZE = 25

  def index
    @query = params[:q].to_s.strip
    customers = ArchiveCustomer.order(:name, :company_id)
    customers = customers.where("name ILIKE ?", pattern) if @query.present?
    @customers = page(customers, :page)
    @unassigned = QuoteSnapshot.where(customer_id: nil).exists? ||
      JobSnapshot.where(customer_id: nil).exists? || InvoiceSnapshot.where(customer_id: nil).exists?
  end

  def show
    @customer = ArchiveCustomer.find(params[:id])
    @query = params[:q].to_s.strip
    quotes = @customer.quote_snapshots.order(issued_at: :desc, id: :desc)
    jobs = @customer.job_snapshots.order(date_logged_in: :desc, id: :desc)
    invoices = @customer.invoice_snapshots.order(when_invoiced: :desc, id: :desc)

    if @query.present?
      quotes = quotes.where(
        "CAST(quote_id AS text) ILIKE :q OR client_reference ILIKE :q OR client_contact ILIKE :q", q: pattern
      )
      jobs = jobs.where(
        "CAST(job_id AS text) ILIKE :q OR customer_reference ILIKE :q OR project_site ILIKE :q " \
        "OR customer_purchase_order ILIKE :q OR EXISTS (SELECT 1 FROM job_samples " \
        "WHERE job_samples.job_snapshot_id = job_snapshots.id " \
        "AND (job_samples.sample_number ILIKE :q OR job_samples.customer_reference ILIKE :q))", q: pattern
      )
      invoices = invoices.where("invoice_number ILIKE :q OR client_contact ILIKE :q", q: pattern)
    end

    @quotes = page(quotes, :quotes_page)
    @jobs = page(jobs, :jobs_page)
    @invoices = page(invoices, :invoices_page)
  end

  private

  def pattern
    "%#{ActiveRecord::Base.sanitize_sql_like(@query)}%"
  end

  def page(scope, key)
    raw = params[key].presence || "1"
    raise ActionController::BadRequest, "Invalid page" unless raw.is_a?(String) && raw.match?(/\A[1-9][0-9]{0,16}\z/)

    number = raw.to_i
    offset = (number - 1) * PAGE_SIZE
    raise ActionController::BadRequest, "Invalid page" if offset > 9_223_372_036_854_775_807

    rows = scope.limit(PAGE_SIZE + 1).offset(offset).to_a
    { rows: rows.first(PAGE_SIZE), number: number, more: rows.length > PAGE_SIZE, key: key }
  end
end
