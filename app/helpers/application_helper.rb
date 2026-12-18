module ApplicationHelper
  def trends_cell(value, extra_class = nil)
    blank = value.blank?
    content_tag(:div, blank ? "-" : value, class: [ "trends-cell", extra_class, ("trends-empty" if blank) ].compact)
  end

  def quote_archive_status(quote)
    status = quote.source_state_name.present? ? "Source status at import: #{quote.source_state_name}" : "Source status not imported"
    return status if quote.source_current_attempt_id.nil?

    issue = quote.source_current_attempt_id == quote.id ? "Current issue at import" : "Not current at import"
    "#{status}; #{issue}"
  end

  def note_colour_style(colour)
    "color: #{colour}" if colour.to_s.match?(/\A#?[0-9A-Za-z]{3,20}\z/)
  end

  # Collapses sample numbers into ranges, e.g. [1, 2, 3, 5] => "001-003, 005".
  def sample_ranges(numbers)
    numbers.sort.slice_when { |a, b| b != a + 1 }.map do |run|
      run.size > 1 ? "#{format('%03d', run.first)}-#{format('%03d', run.last)}" : format("%03d", run.first)
    end.join(", ")
  end

  def quote_currency(quote)
    Nokogiri::HTML.fragment(quote.currency_string.to_s).text
  end

  def job_invoice_links(jobissue_id)
    types = Sal::Invoice.connection.select_rows("SELECT invoice_type_id, name FROM sal.invoice_types").to_h { |id, name| [ id.to_i, name ] }
    Sal::Invoice.joins("JOIN sal.invoices_to_jobs ij ON ij.invoice_invoice_id = sal.invoices.invoice_id")
                .where("ij.jobissue_jobissue_id = ? AND ij.expired = 0", jobissue_id).order(:when_invoiced, :invoice_id).distinct.map do |invoice|
      link_to "#{types[invoice.invtype_invoice_type_id.to_i] || 'Invoice'} #{InvoiceDetail.number_for(invoice)}", invoice_path(invoice.invoice_id.to_i)
    end
  end

  def invoice_amount(amount, detail)
    return "-" if amount.nil?

    number_to_currency(amount, unit: detail.currency.to_s)
  end

  def archive_amount(amount, record)
    return "Not recorded" if amount.nil?

    unit = quote_currency(record)
    return "#{number_with_precision(amount, precision: 2, delimiter: ',')} (currency not recorded)" if unit.blank?

    number_to_currency(amount, unit: unit)
  end

  def analysis_lod(analysis)
    analysis = analysis.analysis_definition
    LegacyLod.format(analysis.lod, analysis.significant_figures, analysis.maximum_decimal_places) || "—"
  end

  def analysis_units(analysis)
    analysis = analysis.analysis_definition
    return "—" if analysis.units_top_id.nil?
    return "Unknown unit ##{analysis.units_top_id}" if analysis.units_top_name.nil?
    return "—" if analysis.units_top_name.casecmp?("ABSOLUTE")

    top = sanitize(analysis.units_top_name, tags: %w[sup sub], attributes: [])
    return top if analysis.units_bottom_id.nil? || analysis.units_bottom_name&.casecmp?("ABSOLUTE")
    return safe_join([ top, "/Unknown unit ##{analysis.units_bottom_id}" ]) if analysis.units_bottom_name.nil?

    safe_join([ top, "/", sanitize(analysis.units_bottom_name, tags: %w[sup sub], attributes: []) ])
  end

  def analysis_accreditation(analysis)
    definition = analysis.analysis_definition
    definition.accreditation || (analysis.accreditation_id ? "Unknown accreditation ##{analysis.accreditation_id}" : "—")
  end

  def analysis_accreditation_codes(analysis)
    [ analysis.analysis_definition.accreditation_reportcode, analysis.subcontract_reportcode ].compact.join.presence || "—"
  end
end
