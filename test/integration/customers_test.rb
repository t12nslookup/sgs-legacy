require "test_helper"

class CustomersTest < ActionDispatch::IntegrationTest
  setup do
    @customer = ArchiveCustomer.create!(company_id: 1, name: "Example")
    other = ArchiveCustomer.create!(company_id: 2, name: "Example")
    @quote = QuoteSnapshot.create!(id: 10, quote_id: 100, issue_number: 1,
                                   customer_id: @customer.id, extracted_at: Time.current)
    QuoteSnapshot.create!(id: 11, quote_id: 101, issue_number: 1, customer_id: @customer.id, extracted_at: Time.current)
    QuoteSnapshot.create!(id: 12, quote_id: 102, issue_number: 1, customer_id: other.id, extracted_at: Time.current)
    @job = JobSnapshot.create!(id: 20, job_id: 200, issue_number: 1, quote_id: 100,
                               customer_id: @customer.id, extracted_at: Time.current)
    @job.job_samples.create!(source_sample_id: 30, sample_number: "1", customer_reference: "Borehole A")
    JobSnapshot.create!(id: 21, job_id: 201, issue_number: 1, quote_id: 100,
                        customer_id: @customer.id, extracted_at: Time.current)
    InvoiceSnapshot.create!(id: 30, invoice_number: "INV42", customer_id: @customer.id, extracted_at: Time.current)
  end

  test "selects by source company ID and keeps unlinked quotes visible" do
    get root_path
    assert_response :success
    assert_select "a[href=?]", customer_path(1)
    assert_select "a[href=?]", customer_path(2)

    get customer_path(@customer)
    assert_response :success
    assert_select "a[href=?]", quote_path(10)
    assert_select "a[href=?]", quote_path(11)
    assert_select "a[href=?]", quote_path(12), count: 0
    assert_select "a[href=?]", job_path(20)
    assert_select "a[href=?]", contract_review_job_path(20)
    assert_select "a[href=?]", invoice_path(30)
    assert_select "a[href=?]", documents_path(quote: 100), count: 0
    assert_select ".notice", /not yet imported/
  end

  test "filters by sample reference without treating wildcard characters as search syntax" do
    get customer_path(@customer, q: "Borehole")
    assert_select "a[href=?]", job_path(20)
    assert_select "a[href=?]", job_path(21), count: 0
    assert_select "a[href=?]", quote_path(10), count: 0

    get customer_path(@customer, q: "%")
    assert_select "a[href=?]", job_path(20), count: 0
    assert_select "a[href=?]", quote_path(10), count: 0
  end

  test "shows all linked jobs independently of quote issues" do
    get quote_path(@quote)
    assert_select "a[href=?]", job_path(20)
    assert_select "a[href=?]", job_path(21)
    assert_select "a[href=?]", documents_path(quote: 100), count: 0

    get job_path(@job)
    assert_select "a[href=?]", quote_path(@quote)
    assert_select "a[href=?]", documents_path(job: 200, review: "contract")
    assert_select "a[href=?]", documents_path(job: 200, review: "microbiology")
    assert_match "exact issue used by this job has not been established", response.body
  end

  test "shows expired and non-current quote issues without filtering them out" do
    @quote.update!(issue_number: 2, source_state_name: "Expired", source_state_code: 9, source_current_attempt_id: 10)
    QuoteSnapshot.create!(id: 13, quote_id: 100, issue_number: 1, customer_id: @customer.id,
                          source_state_name: "Issued", source_state_code: 3,
                          source_current_attempt_id: 10, extracted_at: Time.current)
    get customer_path(@customer)
    assert_select "a[href=?]", quote_path(10)
    assert_select "a[href=?]", quote_path(13)
    assert_match "Source status at import: Expired; Current issue at import", response.body
    assert_match "Source status at import: Issued; Not current at import", response.body

    get quote_path(10)
    assert_match "Source status at import: Expired; Current issue at import", response.body
    get quote_path(13)
    assert_match "Source status at import: Issued; Not current at import", response.body
  end

  test "paginates without hiding subsequent imported records" do
    26.times do |index|
      QuoteSnapshot.create!(id: 1000 + index, quote_id: 2000 + index, issue_number: 1,
                            customer_id: @customer.id, extracted_at: Time.current)
    end
    get customer_path(@customer)
    assert_select "a", text: "Next", minimum: 1
    next_page = css_select("a").find { |link| link.text == "Next" }["href"]
    get next_page
    assert_response :success
    assert_select "a", text: "Previous", minimum: 1
    assert_select "a[href=?]", quote_path(10)
    previous_page = css_select("a").find { |link| link.text == "Previous" }["href"]
    get previous_page
    assert_response :success
    assert_select "a", text: "Next", minimum: 1
  end
end
