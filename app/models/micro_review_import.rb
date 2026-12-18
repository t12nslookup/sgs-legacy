# == Schema Information
#
# Table name: micro_review_imports
#
#  extracted_at :datetime         not null
#  job_id       :decimal(38, )    not null, primary key
#
class MicroReviewImport < ApplicationRecord
  self.primary_key = "job_id"

  def readonly?
    true
  end
end
