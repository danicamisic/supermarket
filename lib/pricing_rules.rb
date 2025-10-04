# frozen_string_literal: true

require 'bigdecimal'
require 'bigdecimal/util'

module PricingRules
  def self.counts(items)
    items.tally
  end

  class BuyOneGetOneFree
    def initialize(code)
      @code = code
    end

    def apply(items, catalog)
      count = PricingRules.counts(items)[@code].to_i
      return 0.to_d if count < 2

      unit = catalog.fetch(@code).fetch(:price)
      free_items = count / 2
      -(unit * free_items)
    end
  end

  class BulkPrice
    def initialize(code, threshold:, new_price:)
      @code = code
      @threshold = threshold
      @new_price = new_price
    end

    def apply(items, catalog)
      count = PricingRules.counts(items)[@code].to_i
      return 0.to_d if count < @threshold

      old_price = catalog.fetch(@code).fetch(:price)
      per_unit_discount = old_price - @new_price
      -(per_unit_discount * count)
    end
  end

  class GroupDiscountUnitPrice
    def initialize(code, threshold:, factor:)
      @code = code
      @threshold = threshold
      @factor = factor
    end

    def apply(items, catalog)
      count = PricingRules.counts(items)[@code].to_i
      return 0.to_d if count < @threshold

      old_price = catalog.fetch(@code).fetch(:price)
      new_price = old_price * @factor
      per_unit_discount = old_price - new_price
      -(per_unit_discount * count)
    end
  end
end
