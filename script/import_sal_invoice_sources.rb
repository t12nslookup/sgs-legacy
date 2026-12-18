#!/usr/bin/env ruby
require "optparse"

options = {}
OptionParser.new do |parser|
  parser.banner = "Usage: bundle exec ruby script/import_sal_invoice_sources.rb --oracle-user USER --oracle-alias ALIAS --password-file PATH"
  parser.on("--oracle-user USER") { |value| options[:user] = value }
  parser.on("--oracle-alias ALIAS") { |value| options[:alias] = value }
  parser.on("--password-file PATH") { |value| options[:password_file] = value }
  parser.on("-h", "--help") { puts parser; exit }
  parser.parse!
  abort(parser.to_s) unless options.values_at(:user, :alias, :password_file).all? && ARGV.empty?
end

abort "Import is restricted to the development database" unless ENV.fetch("RAILS_ENV", "development") == "development"
ENV["SGS_ARCHIVE_WRITER"] = "1"
require_relative "../config/environment"
require "oci8"

connection = ActiveRecord::Base.connection
target = connection.select_one("SELECT current_database() AS database, inet_server_addr() AS server_address")
unless target["database"] == "sgs_quote_pilot_development" && target["server_address"].nil?
  abort "Import requires the local sgs_quote_pilot_development database over a Unix socket"
end
ActiveRecord::Base.logger = nil

password = File.read(options[:password_file], encoding: "UTF-8").sub(/\r?\n\z/, "")
abort "Password file must contain one non-empty line" if password.empty? || password.match?(/[\r\n]/)
oracle = OCI8.new(options[:user], password, options[:alias])
begin
  importer = SalInvoiceSourceImporter.new(oracle, connection)
  invoice_ids = importer.invoice_ids_for_jobs
  abort "No invoices were found for the imported jobs" if invoice_ids.empty?
  puts "Importing #{invoice_ids.length} invoices"
  counts = importer.import!(invoice_ids)
  counts.each { |table, count| puts "#{table}: #{count} rows" }
ensure
  oracle.logoff
end
