class InvoicesController < ApplicationController
  def index
    @invoices = Sal::Invoice.order(when_invoiced: :desc, invoice_id: :desc).to_a
    @type_names = Sal::Invoice.connection.select_rows("SELECT invoice_type_id, name FROM sal.invoice_types").to_h { |id, name| [ id.to_i, name ] }
    @snapshot_only = InvoiceSnapshot.where.not(id: @invoices.map { |invoice| invoice.invoice_id.to_i }).order(id: :desc)
  end

  def show
    source = Sal::Invoice.find_by(invoice_id: params[:id])
    return show_snapshot unless source && source.invtype_invoice_type_id

    @detail = InvoiceDetail.new(source)
    @imported_job_ids = JobSnapshot.where(id: @detail.references.map(&:jobissue_id)).pluck(:id)
    @pdf_present = pdf_file?(@detail.pdf_path)
    render :detail
  end

  def pdf
    id = Integer(params[:id], 10, exception: false)
    raise ActiveRecord::RecordNotFound unless id&.positive?

    path = InvoiceDetail.pdf_path(id)
    raise ActiveRecord::RecordNotFound unless pdf_file?(path)

    response.headers["X-Content-Type-Options"] = "nosniff"
    response.headers["Content-Security-Policy"] = "sandbox; default-src 'none'; style-src 'unsafe-inline'"
    send_file path, type: "application/pdf", disposition: "inline", filename: "#{id}.pdf"
  end

  private

  def pdf_file?(path)
    File.lstat(path).file?
  rescue SystemCallError
    false
  end

  def show_snapshot
    @invoice = InvoiceSnapshot.includes(:source_invoice, :invoice_snapshot_items, :invoice_snapshot_jobs).find(params[:id])
    snapshot_items = @invoice.invoice_snapshot_items.to_a
    source_invoice = @invoice.source_invoice
    source_items = source_invoice&.invoice_items&.where(expired: 0)&.to_a
    if source_items && source_items.map { |item| item.id.to_i }.sort == snapshot_items.map(&:id).sort
      @invoice_details = source_invoice
      @item_values = source_items.index_by { |item| item.id.to_i }
    else
      @invoice_details = @invoice
      @item_values = snapshot_items.index_by(&:id)
      @invoice_source_issue = source_invoice ? "the source analysis rows differ from the copied invoice" : "the source invoice was not imported"
    end
    @imported_job_ids = JobSnapshot.where(id: @invoice.invoice_snapshot_jobs.map(&:jobissue_id)).pluck(:id)
    render :show
  end
end
