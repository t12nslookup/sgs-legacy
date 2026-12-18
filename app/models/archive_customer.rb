# == Schema Information
#
# Table name: archive_customers
#
#  name       :string           not null
#  company_id :bigint           not null, primary key
#
class ArchiveCustomer < ApplicationRecord
  self.primary_key = :company_id

  has_many :quote_snapshots, foreign_key: :customer_id
  has_many :job_snapshots, foreign_key: :customer_id
  has_many :invoice_snapshots, foreign_key: :customer_id
end
