class ResultsTrendsTable
  class TooManyCells < StandardError; end

  Cell = Data.define(:values, :status, :description) do
    def text
      values.join("\n")
    end
  end

  attr_reader :label, :samples, :rows, :attribute_names, :cell_count, :result_count

  def initialize(matrix, sample_type, results, attributes, search, max_cells:, thresholds: ResultsTrendsThresholds.new([], []))
    @label = matrix == sample_type ? matrix : "#{sample_type} analysed as #{matrix}"
    @attributes = attributes
    visible = search.show_non_detects ? results : results.reject { |result| OnlineResult.new(result).non_detected? }
    @samples = visible.map { |result| sample_key(result) }.uniq
    @samples.sort_by! do |sample|
      reference = sample[:customer_ref].to_s.downcase
      search.sort_by_date ? [ sample[:logged_in], reference, sample[:job_id], sample[:number] ] :
        [ reference, sample[:job_id], sample[:number] ]
    end
    @attribute_names = @samples.flat_map { |sample| attributes.fetch(sample[:id], []).map { |attr| attr["name"] } }.uniq.sort
    @result_count = visible.size
    grouped = results.group_by { |result| row_key(result, search.extra_details) }
    visible_grouped = visible.group_by { |result| row_key(result, search.extra_details) }
    grouped.select! { |key, _| visible_grouped.key?(key) }
    @cell_count = grouped.empty? ? 0 : @samples.size * (grouped.size + @attribute_names.size + 6)
    raise TooManyCells if @cell_count > max_cells

    @rows = grouped.map do |key, group|
      Row.new(key, group, visible_grouped.fetch(key), @samples, thresholds)
    end.sort_by { |row| row.name.to_s.downcase }
  end

  def attribute_values(sample, name)
    @attributes.fetch(sample[:id], []).select { |attr| attr["name"] == name }.map { |attr| attr["value"] }.compact.uniq.join(" / ")
  end

  def grid(search, include_cells: false)
    count = 4 + (search.extra_details ? 4 : 0) + (search.statistics ? 3 : 0)
    metadata = [
      [ "SGS sample reference", samples.map { |sample| "#{sample[:job_id]} #{format('%03d', sample[:number])}" } ],
      [ "Customer sample reference", samples.map { |sample| sample[:customer_ref] } ],
      [ "Type", samples.map { |sample| sample[:type] } ],
      [ "Site", samples.map { |sample| sample[:site] } ],
      [ "Logged in", samples.map { |sample| sample[:logged_in]&.strftime("%d %b %y") } ]
    ]
    attribute_names.each { |name| metadata << [ name, samples.map { |sample| attribute_values(sample, name) } ] }
    grid = metadata.map { |name, values| [ name ] + Array.new(count - 1) + values }
    headings = [ "Determinand" ]
    headings.concat([ "Test sample", "Technique", "Accreditation", "Default LOD" ]) if search.extra_details
    headings.concat([ "Units", "No. samples analysed", "Positives found" ])
    headings.concat([ "Min", "Mean", "Max" ]) if search.statistics
    grid << (headings + samples.map { |sample| "#{sample[:job_id]} #{format('%03d', sample[:number])}" })
    rows.each do |row|
      values = [ row.name ]
      values.concat([ row.extraction, row.technique, row.accreditation, row.default_lod&.to_s("F") ]) if search.extra_details
      values.concat([ row.units, row.count, row.positives ])
      values.concat([ row.minimum, row.mean, row.maximum ]) if search.statistics
      grid << (values + row.cells.map { |cell| include_cells ? cell : cell.text })
    end
    search.report_style == "vertical" ? grid.transpose : grid
  end

  private

  def sample_key(result)
    {
      id: result["sample_id"].to_i, number: result["sample_number"].to_i,
      job_id: result["job_id"].to_i, customer_ref: result["customer_ref"],
      type: result["trivial_name"], site: result["project_site"], logged_in: result["date_logged_in"]
    }
  end

  def row_key(result, extra)
    short = result["short_test_name"]
    name = short.to_s.length <= 8 ? result["full_test_name"] : short
    key = [ name, result["top_units_id"], result["bottom_units_id"], result["matrix_id"], result["testname_id"] ]
    key.concat(result.values_at("extraction_technique", "short_technique_name", "accreditation_name", "default_lod")) if extra
    key
  end

  class Row
    attr_reader :name, :units, :count, :positives, :minimum, :maximum, :mean, :cells,
                :extraction, :technique, :accreditation, :default_lod

    def initialize(key, results, visible_results, samples, thresholds)
      @name = key[0]
      @extraction, @technique, @accreditation, @default_lod = key[5..8] if key.size > 5
      first = results.first
      @units = format_units(first["top_units"], first["bottom_units"])
      @count = results.size
      positive_results = results.select { |result| positive?(result) }
      less_than_results = visible_results.select { |result| less_than?(result) }
      @positives = positive_results.size
      lowest = less_than_results.min_by { |result| lod(result) } || positive_results.min_by { |result| result["result_value"] }
      highest = positive_results.max_by { |result| result["result_value"] } || less_than_results.max_by { |result| lod(result) }
      @minimum = value(lowest, indicator: false) if lowest
      @maximum = value(highest, indicator: false) if highest
      if positive_results.any?
        average = positive_results.sum { |result| result["result_value"] } / positive_results.size
        @mean = LegacyLod.format(average, first["significant_figures"]&.to_i, first["maximum_decimal_places"]&.to_i)
      end
      grouped = results.group_by { |result| [ result["sample_id"].to_i, result["job_id"].to_i, result["sample_number"].to_i ] }
      @cells = samples.map do |sample|
        entries = grouped.fetch([ sample[:id], sample[:job_id], sample[:number] ], [])
        assessment = ResultsTrendsThresholds.combine(entries.map { |result| thresholds.assess(result) }) if entries.any?
        Cell.new(entries.map { |result| value(result) }, assessment&.status, assessment&.description)
      end
    end

    private

    def format_units(top, bottom)
      return "" if top == "ABSOLUTE" && bottom == "ABSOLUTE"
      return bottom.to_s if top == "ABSOLUTE"
      return top.to_s if bottom == "ABSOLUTE"

      [ top, bottom ].compact.join("/")
    end

    def lod(result)
      OnlineResult.new(result).lod
    end

    def less_than?(result)
      online_result = OnlineResult.new(result)
      online_result.non_detected? && !online_result.lod.nil?
    end

    def positive?(result)
      !result["result_value"].nil? && !OnlineResult.new(result).non_detected?
    end

    def value(result, indicator: true)
      number = result["result_value"]
      text = if result["not_detected"] == 1 && lod(result).nil?
        "N.D."
      elsif less_than?(result)
        "<#{OnlineResult.new(result).decimal(lod(result))}"
      elsif number
        LegacyLod.format(number, result["significant_figures"]&.to_i, result["maximum_decimal_places"]&.to_i)
      else
        ""
      end
      [ (result["indicator_name"] if indicator), text ].compact.reject(&:blank?).join(" ")
    end
  end
end
