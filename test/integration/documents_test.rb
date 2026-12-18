require "test_helper"
require "tmpdir"
require "zlib"

class DocumentsTest < ActionDispatch::IntegrationTest
  setup do
    @old_root = Rails.configuration.x.documents_root
    @root = Dir.mktmpdir("sgs-documents")
    Rails.configuration.x.documents_root = @root
    Dir.mkdir(File.join(@root, "123"))
    File.binwrite(File.join(@root, "123", "report.pdf"), "%PDF-example")
    File.write(File.join(@root, "123", "message.html"), "<script>alert(1)</script>")
    Zlib::GzipWriter.open(File.join(@root, "123", "scan.pnm.gz")) { |file| file.write("P5\n2 1\n255\n\x00\xff".b) }
    File.write(File.join(@root, "123", "bad.pnm.gz"), "not gzip")
    File.symlink("/etc/passwd", File.join(@root, "123", "outside.pdf"))
    File.symlink("/etc", File.join(@root, "456"))
    %w[9Chemistry.pdf 10Pesticide.pdf 1503266Pesticide.pdf 1503297Pesticide.pdf
       1503297Email14-JUN-202418:32.html 1616316SampleReport.pdf
       1616316SampleReport2.pdf 1616316SampleReport10.pdf 1616316food.csv
       1616316Email03-DEC-202615:36.html 999Email01-JAN-202400:00.html
       123Email-12:02:40-13:Jun:2024.html 123Email-12:36:53-13:Jun:2024.html
       123Email-unmatched.html Invoice-1481643.pdf microreview-123.pdf
       review-123-12:02:40-13:Jun:2024.pdf review-123-12:36:53-13:Jun:2024.pdf
       scan.log scans.log unknown.xyz].each do |name|
      File.write(File.join(@root, "123", name), "example")
    end
  end

  test "previews a compressed PNM scan without changing its original" do
    path = File.join(@root, "123", "scan.pnm.gz")
    original = File.binread(path)
    get document_file_path(job: "123", name: "scan.pnm.gz", preview: 1)
    assert_response :success
    assert_equal "image/png", response.media_type
    assert response.body.start_with?("\x89PNG\r\n\x1a\n".b)
    assert_equal [ 2, 1 ], response.body.byteslice(16, 8).unpack("NN")
    assert_equal original, File.binread(path)

    get document_file_path(job: "123", name: "scan.pnm.gz")
    assert_response :success
    assert_equal original, response.body
    assert_match "attachment", response.headers["Content-Disposition"]

    get document_file_path(job: "123", name: "bad.pnm.gz", preview: 1)
    assert_response :unprocessable_entity
    assert_match "could not be decoded", response.body
  end

  teardown do
    Rails.configuration.x.documents_root = @old_root
    FileUtils.remove_entry(@root)
  end

  test "finds a job without showing symlinks" do
    get documents_path(job: "123")
    assert_response :success
    assert_select "td", text: "report.pdf"
    assert_select "td", text: "outside.pdf", count: 0
  end

  test "groups reports numerically with their files and matching report emails" do
    get documents_path(job: "123")
    assert_response :success
    assert_equal [ "Report 9", "Report 10", "Report 1503266", "Report 1503297", "Report 1616316" ],
                 css_select("h4").map(&:text)
    sample_report = css_select("h4").find { |node| node.text == "Report 1616316" }.next_element
    assert_match(/SampleReport2\.pdf.*SampleReport10\.pdf/m, sample_report.text)
    assert_match(/SampleReport - Sample 2 \(filename suffix\)/, sample_report.text)
    assert_includes sample_report.text, "1616316food.csv"
    assert_includes sample_report.text, "1616316Email03-DEC-202615:36.html"
    assert_includes sample_report.text, "Report email (matching report number)"

    pesticide = css_select("h4").find { |node| node.text == "Report 1503297" }.next_element
    assert_includes pesticide.text, "1503297Pesticide.pdf"
    assert_includes pesticide.text, "1503297Email14-JUN-202418:32.html"
    assert_not_includes pesticide.text, "1503266Pesticide.pdf"
    assert_select "a[href=?]", document_file_path(job: "123", name: "1503297Pesticide.pdf", preview: 1)
  end

  test "pairs review emails by timestamp and retains other files and emails" do
    get documents_path(job: "123")
    assert_response :success
    {
      "Other emails" => "999Email01-JAN-202400:00.html",
      "Job emails" => "123Email-unmatched.html",
      "Invoices" => "Invoice-1481643.pdf",
      "Microbiology reviews" => "microreview-123.pdf",
      "Contract reviews" => "review-123-12:02:40-13:Jun:2024.pdf",
      "Scanned files" => "scan.pnm.gz",
      "Other files" => "unknown.xyz"
    }.each do |category, filename|
      heading = css_select("h3").find { |node| node.text == category }
      assert heading, "missing category #{category}"
      assert_includes heading.next_element.text, filename
      assert_select "a[href=?]", document_file_path(job: "123", name: filename)
    end
    reviews = css_select("h3").find { |node| node.text == "Contract reviews" }.next_element
    assert_match(/review-123-12:02:40.*123Email-12:02:40.*review-123-12:36:53.*123Email-12:36:53/m, reviews.text)
    assert_match(/Job email \(matching review timestamp\)/, reviews.text)
    assert_select "td", text: "scan.log", count: 0
    assert_select "td", text: "scans.log", count: 0
  end

  test "keeps ambiguous job emails separate rather than attaching them to reports or reviews" do
    File.write(File.join(@root, "123", "123SampleReport.pdf"), "example")
    File.write(File.join(@root, "123", "review-123-12:02:40-13:Jun:2024.PDF"), "example")
    get documents_path(job: "123")
    assert_response :success
    report = css_select("h4").find { |node| node.text == "Report 123" }.next_element
    assert_not_includes report.text, "123Email-12:02:40-13:Jun:2024.html"
    job_emails = css_select("h3").find { |node| node.text == "Job emails" }.next_element
    assert_includes job_emails.text, "123Email-12:02:40-13:Jun:2024.html"
    reviews = css_select("h3").find { |node| node.text == "Contract reviews" }.next_element
    assert_not_includes reviews.text, "123Email-12:02:40-13:Jun:2024.html"
    assert_includes reviews.text, "123Email-12:36:53-13:Jun:2024.html"
  end

  test "does not browse quote files" do
    [ documents_path(quote: "10219"), documents_path(job: "123", quote: "10219"),
      document_file_path(quote: "10219", name: "10219.pdf") ].each do |path|
      get path
      assert_response :not_found
    end
  end

  test "finds distinct original review versions without mixing other files" do
    File.write(File.join(@root, "123", "microreview-123-12:00.pdf"), "example")
    File.write(File.join(@root, "123", "microreview-1234-12:00.pdf"), "other job")
    File.symlink("/etc/passwd", File.join(@root, "123", "microreview-123-outside.pdf"))

    get documents_path(job: "123", review: "microbiology")
    assert_response :success
    assert_select "a[href=?]", document_file_path(job: "123", name: "microreview-123.pdf", preview: 1)
    assert_select "a[href=?]", document_file_path(job: "123", name: "microreview-123-12:00.pdf", preview: 1)
    assert_select "a[href=?]", document_file_path(job: "123", name: "microreview-1234-12:00.pdf"), count: 0
    assert_select "a[href=?]", document_file_path(job: "123", name: "microreview-123-outside.pdf"), count: 0
    assert_select "a[href=?]", document_file_path(job: "123", name: "review-123-12:02:40-13:Jun:2024.pdf"), count: 0
    assert_select "a[href=?]", documents_path(job: "123")

    get documents_path(job: "123", review: "contract")
    assert_response :success
    assert_select "a[href=?]", document_file_path(job: "123", name: "review-123-12:02:40-13:Jun:2024.pdf", preview: 1)
    assert_select "a[href=?]", document_file_path(job: "123", name: "review-123-12:36:53-13:Jun:2024.pdf", preview: 1)
    assert_select "a[href=?]", document_file_path(job: "123", name: "microreview-123.pdf"), count: 0

    get documents_path(job: "123", review: "unknown")
    assert_response :not_found
  end

  test "explains when a job has no original review PDFs" do
    Dir.mkdir(File.join(@root, "789"))
    get documents_path(job: "789", review: "microbiology")
    assert_response :success
    assert_match "No matching original review PDFs were found", response.body
  end

  test "previews PDFs and sandboxes archived HTML" do
    get document_file_path(job: "123", name: "report.pdf", preview: 1)
    assert_response :success
    assert_equal "%PDF-example", response.body
    assert_match "inline", response.headers["Content-Disposition"]
    assert_equal "application/pdf", response.media_type
    assert_match "sandbox", response.headers["Content-Security-Policy"]

    get document_file_path(job: "123", name: "message.html", preview: 1)
    assert_response :success
    assert_match "inline", response.headers["Content-Disposition"]
    assert_equal "text/html", response.media_type
    assert_match "sandbox", response.headers["Content-Security-Policy"]
    assert_match "default-src 'none'", response.headers["Content-Security-Policy"]
    assert_match "form-action 'none'", response.headers["Content-Security-Policy"]
    assert_no_match "allow-scripts", response.headers["Content-Security-Policy"]
    assert_equal "nosniff", response.headers["X-Content-Type-Options"]
    get document_file_path(job: "123", name: "message.html")
    assert_match "attachment", response.headers["Content-Disposition"]
    assert_equal "application/octet-stream", response.media_type
  end

  test "rejects traversal and symlinks" do
    [ { job: "../123", name: "report.pdf" }, { job: "123", name: "../report.pdf" },
      { job: "123", name: "outside.pdf" }, { job: "456", name: "passwd" } ].each do |params|
      get document_file_path(params)
      assert_response :not_found
    end
  end

  test "reports an unavailable document root separately from a missing job" do
    get documents_path(job: "999")
    assert_response :success
    assert_select ".notice", /No folder was found for this job/
    assert_select "input[name=job][value='999']"

    get document_file_path(job: "999", name: "missing.pdf")
    assert_response :not_found

    Rails.configuration.x.documents_root = File.join(@root, "missing")
    get documents_path(job: "123")
    assert_response :service_unavailable
  end
end
