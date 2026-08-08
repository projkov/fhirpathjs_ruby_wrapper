# frozen_string_literal: true

require 'spec_helper'

RSpec.describe FHIRPathRuby::Pool do
  let(:patient) { { resourceType: 'Patient', name: [{ given: %w[Alex] }] } }

  it 'evaluates expressions using pooled engines' do
    pool = described_class.new(size: 2, timeout: 5)
    expect(pool.evaluate('name.given', patient)).to eq(['Alex'])
  end

  it 'serves concurrent evaluations from a bounded pool of engines' do
    pool = described_class.new(size: 2, timeout: 5)

    results = Array.new(10) do
      Thread.new { pool.evaluate('name.given', patient) }
    end.map(&:value)

    expect(results).to all(eq(['Alex']))
  end

  describe 'FHIRPathRuby.evaluate' do
    it 'delegates to the default pool' do
      expect(FHIRPathRuby.evaluate('name.given', patient)).to eq(['Alex'])
    end
  end

  describe 'FHIRPathRuby.configure' do
    it 'rebuilds the default pool with the new configuration' do
      FHIRPathRuby.configure { |c| c.pool_size = 1 }

      expect(FHIRPathRuby.evaluate('name.given', patient)).to eq(['Alex'])
    end
  end
end
