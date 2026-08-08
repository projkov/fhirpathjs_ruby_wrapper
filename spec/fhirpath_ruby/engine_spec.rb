# frozen_string_literal: true

require 'spec_helper'

RSpec.describe FHIRPathRuby::Engine do
  subject(:engine) { described_class.new }

  let(:patient) do
    {
      resourceType: 'Patient',
      birthDate: '1974-12-25',
      name: [{ given: %w[Alex], family: 'Smith' }],
      active: true
    }
  end

  it 'evaluates a simple path expression against a Hash resource' do
    expect(engine.evaluate('name.given', patient)).to eq(['Alex'])
  end

  it 'evaluates a simple path expression against a JSON string resource' do
    expect(engine.evaluate('name.family', patient.to_json)).to eq(['Smith'])
  end

  it 'returns native Ruby booleans' do
    expect(engine.evaluate('active', patient)).to eq([true])
  end

  it 'returns an empty array when the path does not resolve' do
    expect(engine.evaluate('name.suffix', patient)).to eq([])
  end

  it 'supports environment variables' do
    result = engine.evaluate('%who', patient, who: 'world')
    expect(result).to eq(['world'])
  end

  it 'raises a FHIRPathRuby::EvaluationError on invalid expressions' do
    expect do
      engine.evaluate('name.', patient)
    end.to raise_error(FHIRPathRuby::EvaluationError)
  end

  it 'casts nested JS objects into Ruby hashes with symbol keys' do
    result = engine.evaluate('name', patient)
    expect(result.first).to include(family: 'Smith')
  end
end
