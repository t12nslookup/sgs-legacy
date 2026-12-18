#!/usr/bin/env ruby
require "optparse"

options = { append: false }
OptionParser.new do |parser|
  parser.banner = "Usage: bundle exec ruby script/import_online_results.rb --oracle-user USER --oracle-alias ALIAS --password-file PATH"
  parser.on("--oracle-user USER") { |value| options[:user] = value }
  parser.on("--oracle-alias ALIAS") { |value| options[:alias] = value }
  parser.on("--password-file PATH") { |value| options[:password_file] = value }
  parser.on("--job-ids IDS", "Comma-separated job IDs") { |value| options[:job_ids] = value }
  parser.on("--append", "Append new jobs without replacing existing source rows") { options[:append] = true }
  parser.on("-h", "--help") { puts parser; exit }
  parser.parse!
  abort(parser.to_s) unless options.values_at(:user, :alias, :password_file).all? && ARGV.empty?
end

abort "Import is restricted to the development database" unless ENV.fetch("RAILS_ENV", "development") == "development"
ENV["SGS_ARCHIVE_WRITER"] = "1"
require_relative "../config/environment"
require_relative "../lib/online_results_importer"
require "oci8"

connection = ActiveRecord::Base.connection
target = connection.select_one("SELECT current_database() AS database, inet_server_addr() AS server_address")
unless target["database"] == "sgs_quote_pilot_development" && target["server_address"].nil?
  abort "Import requires the local sgs_quote_pilot_development database over a Unix socket"
end
ActiveRecord::Base.logger = nil
job_ids = if options[:job_ids]
  parts = options[:job_ids].split(",", -1)
  abort "Job IDs must be positive integers" unless parts.all? { |part| part.match?(/\A[1-9]\d*\z/) }
  parts.map(&:to_i)
else
  JobSnapshot.distinct.pluck(:job_id).compact
end
abort "No pilot jobs are available" if job_ids.empty?
password = File.read(options[:password_file], encoding: "UTF-8").sub(/\r?\n\z/, "")
abort "Password file must contain one non-empty line" if password.empty? || password.match?(/[\r\n]/)
oracle = OCI8.new(options[:user], password, options[:alias])
begin
  OnlineResultsImporter.new(oracle, connection).import!(job_ids, append: options[:append]).each { |table, count| puts "#{table}: #{count} rows" }
ensure
  oracle.logoff
end
