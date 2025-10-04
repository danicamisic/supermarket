# frozen_string_literal: true

require 'bigdecimal/util'

class RulesPipeline
  def initialize(rules)
    @rules = Array(rules).freeze
  end

  def apply(items, catalog)
    total_delta = 0.to_d
    trace = []

    @rules.each do |rule|
      delta = rule.apply(items, catalog)
      total_delta += delta
      trace << { rule: rule.class.name, delta: delta }
    end

    [total_delta, trace]
  end
end
