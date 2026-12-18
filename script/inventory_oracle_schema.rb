#!/usr/bin/env ruby
require "json"
require "optparse"
require "oci8"
require_relative "../lib/oracle_schema_inventory"

options = {}
OptionParser.new do |parser|
  parser.banner = "Usage: bundle exec ruby script/inventory_oracle_schema.rb --oracle-user USER --oracle-alias ALIAS --password-file PATH"
  parser.on("--oracle-user USER") { |value| options[:user] = value }
  parser.on("--oracle-alias ALIAS") { |value| options[:alias] = value }
  parser.on("--password-file PATH") { |value| options[:password_file] = value }
  parser.on("-h", "--help") { puts parser; exit }
  parser.parse!
  abort(parser.to_s) unless options.values_at(:user, :alias, :password_file).all? && ARGV.empty?
end

password = File.read(options[:password_file], encoding: "UTF-8").sub(/\r?\n\z/, "")
abort "Password file must contain one non-empty line" if password.empty? || password.match?(/[\r\n]/)
oracle = OCI8.new(options[:user], password, options[:alias])
begin
  puts JSON.pretty_generate(OracleSchemaInventory.new(oracle).collect)
ensure
  oracle.logoff
end
