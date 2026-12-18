class DocumentsController < ApplicationController
  include ActionController::Live

  class DocumentRootUnavailable < StandardError; end

  PREVIEW_TYPES = {
    ".pdf" => "application/pdf",
    ".jpg" => "image/jpeg",
    ".jpeg" => "image/jpeg",
    ".png" => "image/png",
    ".gif" => "image/gif",
    ".webp" => "image/webp",
    ".html" => "text/html",
    ".htm" => "text/html",
    ".txt" => "text/plain"
  }.freeze
  REVIEW_KINDS = {
    "contract" => "review",
    "microbiology" => "microreview"
  }.freeze

  rescue_from Errno::ENOENT, with: :not_found
  rescue_from DocumentRootUnavailable, with: :root_unavailable

  def index
    @job = params[:job].to_s
    raise ActiveRecord::RecordNotFound if params[:quote].present?
    @review_kind = params[:review].presence
    raise ActiveRecord::RecordNotFound if @review_kind && !REVIEW_KINDS.key?(@review_kind)
    return if @job.empty?

    begin
      directory = job_directory(@job)
    rescue Errno::ENOENT
      @missing_job_directory = true
      return
    end
    @files = Dir.children(directory).filter_map do |name|
      next if name.start_with?(".")
      next if %w[scan.log scans.log].include?(name.downcase)

      path = File.join(directory, name)
      stat = File.lstat(path)
      next unless stat.file?

      { name: name, size: stat.size, previewable: previewable?(name) }
    end.sort_by { |file| file[:name].downcase.gsub(/\d+/) { |digits| digits.rjust(32, "0") } }
    if @review_kind
      prefix = REVIEW_KINDS.fetch(@review_kind)
      @files.select! { |file| file[:name].match?(/\A#{prefix}-#{Regexp.escape(@job)}(?:-.*)?\.pdf\z/i) }
    end
  end

  def show
    raise ActiveRecord::RecordNotFound if params[:quote].present?

    directory = job_directory(params[:job].to_s)
    name = params[:name].to_s
    raise ActiveRecord::RecordNotFound unless valid_name?(name)

    path = File.join(directory, name)
    type = PREVIEW_TYPES[File.extname(name).downcase]
    preview = params[:preview] == "1" && previewable?(name)
    response.headers["X-Content-Type-Options"] = "nosniff"
    response.headers["Content-Security-Policy"] =
      "sandbox; default-src 'none'; img-src data:; style-src 'unsafe-inline'; base-uri 'none'; form-action 'none'"
    response.headers["Cache-Control"] = "private, no-store"
    File.open(path, File::RDONLY | File::NOFOLLOW) do |file|
      raise ActiveRecord::RecordNotFound unless file.stat.file?

      if preview && ScanPreview.scan?(name)
        return send_data ScanPreview.png(file, name), filename: name.sub(/\.(?:pnm|pbm|pgm|ppm)(?:\.gz)?\z/i, ".png"),
                         disposition: "inline", type: "image/png"
      end

      send_stream(filename: name, disposition: preview ? "inline" : "attachment",
                  type: preview ? type : "application/octet-stream") do |stream|
        while (chunk = file.read(64.kilobytes))
          stream.write(chunk)
        end
      end
    end
  rescue Errno::ELOOP
    raise ActiveRecord::RecordNotFound
  rescue ScanPreview::Error => error
    render plain: "Scan preview unavailable: #{error.message}", status: :unprocessable_entity
  end

  private

  def job_directory(job)
    raise ActiveRecord::RecordNotFound unless job.match?(/\A[0-9]{1,32}\z/)

    root = begin
      File.realpath(Rails.configuration.x.documents_root)
    rescue Errno::ENOENT
      raise DocumentRootUnavailable
    end
    path = File.join(root, job)
    raise ActiveRecord::RecordNotFound unless File.lstat(path).directory?

    path
  end

  def valid_name?(name)
    name.present? && name.bytesize <= 255 && name != "." && name != ".." &&
      !name.match?(/[\/\\\x00-\x1f\x7f]/)
  end

  def previewable?(name)
    PREVIEW_TYPES.key?(File.extname(name).downcase) || ScanPreview.scan?(name)
  end

  def not_found
    head :not_found
  end

  def root_unavailable
    render plain: "The configured document root is unavailable.", status: :service_unavailable
  end
end
