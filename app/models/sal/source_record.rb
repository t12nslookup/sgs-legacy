module Sal
  class SourceRecord < ApplicationRecord
    self.abstract_class = true

    def readonly?
      true
    end
  end
end
