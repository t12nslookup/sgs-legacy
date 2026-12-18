module DocumentsHelper
  def grouped_documents(files, job)
    reports = {}
    other_files = []
    files.each do |file|
      details = report_details(file[:name])
      if details
        (reports[details[:number]] ||= []) << file.merge(description: details[:description])
      else
        other_files << file
      end
    end

    other_files = other_files.reject do |file|
      number = file[:name][/\A(\d+)email.*\.html?\z/i, 1]
      next false unless number && number != job && reports.key?(number)

      reports[number] << file.merge(description: "Report email (matching report number)")
      true
    end
    categories = other_files.group_by { |file| document_category(file[:name], job) }
    attach_review_emails(categories, job)
    [ reports.sort_by { |number, _| [ number.to_i, number ] }, categories ]
  end

  def document_category(name, job)
    return "Scanned files" if ScanPreview.scan?(name)

    case name
    when /\Amicroreview-/i then "Microbiology reviews"
    when /\Areview-/i then "Contract reviews"
    when /\A(?:invoice-|i_)/i then "Invoices"
    when /\A#{Regexp.escape(job)}email.*\.html?\z/i then "Job emails"
    when /\A\d+email.*\.html?\z/i then "Other emails"
    else "Other files"
    end
  end

  def report_details(name)
    match = name.match(/\A(?<number>\d+)(?<type>[a-z][a-z0-9 _-]*)?\.(?:pdf|csv)\z/i)
    return unless match

    type = match[:type]
    sample = type&.match(/\d+\z/)&.to_s
    type = type.delete_suffix(sample) if sample
    description = [ type, ("Sample #{sample} (filename suffix)" if sample) ].compact.join " - "
    { number: match[:number], description: description.presence }
  end

  def attach_review_emails(categories, job)
    reviews = categories["Contract reviews"] || []
    emails = categories["Job emails"] || []
    review_stamps = reviews.group_by { |file| file[:name][/\Areview-#{Regexp.escape(job)}-(.+)\.pdf\z/i, 1]&.downcase }
    email_stamps = emails.group_by { |file| file[:name][/\A#{Regexp.escape(job)}email-(.+)\.html?\z/i, 1]&.downcase }
    matched_emails = []
    categories["Contract reviews"] = reviews.flat_map do |file|
      stamp = file[:name][/\Areview-#{Regexp.escape(job)}-(.+)\.pdf\z/i, 1]&.downcase
      candidates = email_stamps[stamp]
      next [ file ] unless stamp && review_stamps[stamp].one? && candidates&.one?

      matched_emails << candidates.first
      [ file, candidates.first.merge(description: "Job email (matching review timestamp)") ]
    end if reviews.any?
    if matched_emails.any?
      categories["Job emails"] -= matched_emails
      categories.delete("Job emails") if categories["Job emails"].empty?
    end
  end
end
