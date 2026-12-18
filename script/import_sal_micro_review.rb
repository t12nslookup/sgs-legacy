#!/usr/bin/env ruby
require "optparse"

options = {}
OptionParser.new do |parser|
  parser.banner = "Usage: bundle exec ruby script/import_sal_micro_review.rb --stage reference|details --oracle-user USER --oracle-alias ALIAS --password-file PATH"
  parser.on("--stage STAGE", %w[reference details]) { |value| options[:stage] = value }
  parser.on("--oracle-user USER") { |value| options[:user] = value }
  parser.on("--oracle-alias ALIAS") { |value| options[:alias] = value }
  parser.on("--password-file PATH") { |value| options[:password_file] = value }
  parser.on("-h", "--help") { puts parser; exit }
  parser.parse!
  abort(parser.to_s) unless options.values_at(:stage, :user, :alias, :password_file).all? && ARGV.empty?
end

abort "Import is restricted to the development database" unless ENV.fetch("RAILS_ENV", "development") == "development"
ENV["SGS_ARCHIVE_WRITER"] = "1"
require_relative "../config/environment"
require_relative "../lib/sal_micro_reference_importer"
require_relative "../lib/sal_micro_review_importer"
require "oci8"

connection = ActiveRecord::Base.connection
target = connection.select_one("SELECT current_database() AS database, inet_server_addr() AS server_address")
unless target["database"] == "sgs_quote_pilot_development" && target["server_address"].nil?
  abort "Import requires the local sgs_quote_pilot_development database over a Unix socket"
end
ActiveRecord::Base.logger = nil

job_ids = JobSnapshot.distinct.pluck(:job_id).compact if options[:stage] == "details"
abort "No pilot job IDs are available" if options[:stage] == "details" && job_ids.empty?
password = File.read(options[:password_file], encoding: "UTF-8").sub(/\r?\n\z/, "")
abort "Password file must contain one non-empty line" if password.empty? || password.match?(/[\r\n]/)
oracle = OCI8.new(options[:user], password, options[:alias])
begin
  counts = if options[:stage] == "reference"
    SalMicroReferenceImporter.new(oracle, connection).import!
  else
    SalMicroReviewImporter.new(oracle, connection).import!(job_ids)
  end
  counts.each { |table, count| puts "#{table}: #{count} rows" }
ensure
  oracle.logoff
end
