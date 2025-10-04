# frozen_string_literal: true

require 'bigdecimal'
require 'bigdecimal/util'
require_relative '../lib/checkout'
require_relative '../lib/pricing_rules'

RSpec.describe Checkout do
  let(:catalog) do
    {
      'GR1' => { name: 'Green tea', price: BigDecimal('3.11') },
      'SR1' => { name: 'Strawberries', price: BigDecimal('5.00') },
      'CF1' => { name: 'Coffee', price: BigDecimal('11.23') }
    }
  end

  let(:rules) do
    [
      PricingRules::BuyOneGetOneFree.new('GR1'),
      PricingRules::BulkPrice.new('SR1', threshold: 3, new_price: BigDecimal('4.50')),
      PricingRules::GroupDiscountUnitPrice.new('CF1', threshold: 3, factor: BigDecimal('2') / BigDecimal('3'))
    ]
  end

  it 'raises on unknown SKU' do
    co = described_class.new(rules: rules, catalog: catalog)
    expect { co.scan('BAD') }.to raise_error(ArgumentError)
  end

  it 'plain sum when no rules' do
    co = described_class.new(rules: [], catalog: catalog)
    %w[GR1 SR1 CF1].each { |c| co.scan(c) }
    expect(co.total).to eq(BigDecimal('19.34'))
  end

  context 'with golden baskets from brief' do
    it 'GR1,SR1,GR1,GR1,CF1 -> £22.45' do
      co = described_class.new(rules: rules, catalog: catalog)
      %w[GR1 SR1 GR1 GR1 CF1].each { |c| co.scan(c) }
      expect(co.total).to eq(BigDecimal('22.45'))
    end

    it 'GR1,GR1 -> £3.11' do
      co = described_class.new(rules: rules, catalog: catalog)
      %w[GR1 GR1].each { |c| co.scan(c) }
      expect(co.total).to eq(BigDecimal('3.11'))
    end

    it 'SR1,SR1,GR1,SR1 -> £16.61' do
      co = described_class.new(rules: rules, catalog: catalog)
      %w[SR1 SR1 GR1 SR1].each { |c| co.scan(c) }
      expect(co.total).to eq(BigDecimal('16.61'))
    end

    it 'GR1,CF1,SR1,CF1,CF1 -> £30.57' do
      co = described_class.new(rules: rules, catalog: catalog)
      %w[GR1 CF1 SR1 CF1 CF1].each { |c| co.scan(c) }
      expect(co.total).to eq(BigDecimal('30.57'))
    end
  end

  it 'does not qualify bulk/group when under threshold' do
    co = described_class.new(rules: rules, catalog: catalog)
    %w[SR1 SR1 CF1 CF1].each { |c| co.scan(c) }
    expect(co.total).to eq(BigDecimal('32.46'))
  end

  it 'pipeline is idempotent (conceptual check)' do
    co = described_class.new(rules: rules, catalog: catalog)
    %w[GR1 SR1 GR1].each { |c| co.scan(c) }
    first = co.total
    second = co.total
    expect(first).to eq(second)
  end
end
