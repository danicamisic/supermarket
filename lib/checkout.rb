# frozen_string_literal: true

require 'bigdecimal'
require_relative 'rules_pipeline'

class Checkout
  def initialize(rules:, catalog:)
    @catalog  = catalog.freeze
    @items    = []
    @pipeline = RulesPipeline.new(rules)
  end

  def scan(code)
    raise ArgumentError, 'Unknown code: #{code}' unless @catalog.key?(code)

    @items << code
    self
  end

  def total
    adjustment, = @pipeline.apply(@items, @catalog)
    (base_total + adjustment).round(2)
  end

  private

  def base_total
    @items.sum { |code| @catalog.fetch(code).fetch(:price) }
  end
end
