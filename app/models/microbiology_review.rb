class MicrobiologyReview
  TestColumn = Struct.new(:item_id, :name, :technique, :matrix_id, keyword_init: true)
  MatrixSection = Struct.new(:matrix, :samples, :tests, :attributes, keyword_init: true)

  attr_reader :samples, :sections, :receipts

  def initialize(issue)
    @issue = issue
    @manual_type_id = Sal::TestOnSampleType.where(type_name: "Manual").sole.id
    @group_placeholder_id = Sal::TestName.where(full_test_name: "Group Placeholder").sole.id
    @samples = issue.sample_issues.where(expired: 0).includes(
      sample: [
        :classification, :sample_type, :extraction, :leachate_parent_sample,
        { trivial_matrix: :matrix }, { sample_attributes: :barcode_field },
        { tests_on_samples: [ :assignment_type, { quote_item: [
          :quote_group, { test_and_name: [ :test_name, { test_definition: :technique } ] }
        ] } ] }
      ]
    ).map(&:sample).select { |sample| sample.expired.zero? }.sort_by(&:sample_number)
    @receipts = Sal::ReceiptToJob.where(job_job_id: issue.job_job_id, expired: 0)
      .includes(:receipt).map(&:receipt).sort_by(&:date_received)
    @sections = build_sections
  end

  def attributes_for(samples, include_empty: false)
    samples.flat_map(&:sample_attributes).filter_map do |attribute|
      field = attribute.barcode_field
      field if attribute.expired.zero? && field.expired.zero? && field.editable == 1 &&
        (include_empty || !attribute.value.nil?)
    end.uniq(&:id).sort_by { |field| [ field.name.to_s.upcase, field.id ] }
  end

  def plate_attributes(samples)
    @description_fields ||= Sal::BarcodeField.where(expired: 0, editable: 1)
      .where("name LIKE ?", "%Description%").to_a
    (attributes_for(samples, include_empty: true) + @description_fields)
      .uniq(&:id).sort_by { |field| [ field.name.to_s.upcase, field.id ] }
  end

  def attribute_values(sample, field)
    sample.sample_attributes.select do |attribute|
      attribute.expired.zero? && attribute.barcodefield_barcodefield_id == field.id
    end.map(&:value)
  end

  def plate_samples(test)
    samples.select { |sample| attached?(sample, test) }
  end

  def attached?(sample, test)
    sample.tests_on_samples.any? { |link| link.expired.zero? && link.quoteitem_item_id == test.item_id }
  end

  def matrix_attached?(sample, test)
    sample.tests_on_samples.any? do |link|
      column = test_column(link)
      column && column.item_id == test.item_id && column.matrix_id == test.matrix_id
    end
  end

  def sample_type(sample)
    name = sample.trivial_matrix.trivial_name
    sample.extraction&.to_matrix ? "#{name} (#{sample.extraction.short_name})" : name
  end

  def combined_references(sample)
    samples.select { |child| child.sample_sample_id == sample.id && !child.customer_ref.nil? }
      .map { |child| child.customer_ref.strip }.uniq
  end

  def customer_reference(sample)
    sample.leachate_parent ? sample.leachate_parent_sample&.customer_ref : sample.customer_ref
  end

  private

  def build_sections
    columns = samples.flat_map do |sample|
      sample.tests_on_samples.filter_map { |link| test_column(link) }
    end.uniq { |test| [ test.item_id, test.name, test.technique ] }

    samples.group_by { |sample| sample.trivial_matrix.matrix }.map do |matrix, matrix_samples|
      tests = columns.select { |test| test.matrix_id == matrix.id }
        .sort_by { |test| [ test.name, test.technique, test.item_id ] }
      MatrixSection.new(matrix: matrix, samples: matrix_samples, tests: tests,
                        attributes: attributes_for(matrix_samples))
    end.sort_by { |section| section.matrix.matrix_name }
  end

  def test_column(link)
    return unless link.expired.zero?

    item = link.quote_item
    definition = item.test_and_name
    return unless definition

    test = definition.test_definition
    if definition.testname_testname_id == @group_placeholder_id
      return unless item.quote_group

      name = item.quote_group.group_name
      technique = "Group"
    else
      return unless link.type_type_id == @manual_type_id

      technique = test.technique.short_technique_name
      name = [ test.technique.prefix, definition.test_name.short_test_name, test.technique.postfix ].join(" ").strip
    end
    TestColumn.new(item_id: item.id, name: name, technique: technique, matrix_id: test.matrix_matrix_id)
  end
end
