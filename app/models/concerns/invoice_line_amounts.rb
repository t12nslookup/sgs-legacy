module InvoiceLineAmounts
  def unit_price
    value&.round(2, :half_up)
  end

  def line_total
    unit_price * quantity if unit_price && quantity
  end
end
