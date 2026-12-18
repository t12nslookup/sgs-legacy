# == Schema Information
#
# Table name: public.quote_items
#
#  id                       :bigint           not null, primary key
#  accreditation            :string
#  accreditation_reportcode :string
#  analysis                 :string
#  default_lod              :decimal(, )
#  lod                      :decimal(, )
#  lod_override             :decimal(, )
#  maximum_decimal_places   :integer
#  position                 :integer
#  quote_price              :decimal(, )
#  significant_figures      :integer
#  subcontract_reportcode   :string
#  technique                :string
#  units_bottom_name        :string
#  units_top_name           :string
#  accreditation_id         :bigint
#  quote_group_id           :bigint           not null, indexed
#  subcontract_type_id      :bigint
#  test_and_name_id         :bigint
#  test_definition_id       :bigint
#  test_name_id             :bigint
#  units_bottom_default_id  :bigint
#  units_bottom_id          :bigint
#  units_bottom_override_id :bigint
#  units_top_default_id     :bigint
#  units_top_id             :bigint
#  units_top_override_id    :bigint
#
# Indexes
#
#  index_quote_items_on_quote_group_id  (quote_group_id)
#
# Foreign Keys
#
#  fk_rails_...  (quote_group_id => quote_groups.id)
#
class QuoteItem < ApplicationRecord
  include SourceAnalysis

  self.table_name = "public.quote_items"

  belongs_to :quote_group
end
