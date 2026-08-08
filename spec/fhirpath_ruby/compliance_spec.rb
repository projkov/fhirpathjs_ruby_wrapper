# frozen_string_literal: true

require 'spec_helper'
require 'nokogiri'

# Parses and runs the official HL7 FHIRPath test suite, as published at
# https://github.com/FHIR/fhir-test-cases/blob/master/r4/fhirpath/tests-fhir-r4.xml
#
# The schema is: <tests> > <group> > <test inputfile="..."> > <expression [invalid="..."]>,
# <output type="...">. `invalid` on <expression> means the expression is expected to
# raise during evaluation; otherwise the evaluated result must match the <output> values.
RSpec.describe 'HL7 Official FHIRPath Specification Compliance' do
  # `doc` drives dynamic `it` generation below, so it must be a plain local
  # (available at example-group definition time), not a memoized `let`.
  xml_path = File.expand_path('../fixtures/tests-fhir-r4.xml', __dir__)
  doc = Nokogiri::XML(File.read(xml_path))

  # Casts an <output type="..."> node's text into the string representation
  # fhirpath.js itself would produce, so it can be compared against a
  # stringified evaluation result.
  def expected_value(type, text)
    case type
    when 'date', 'dateTime', 'time'
      text.sub(/\A@T?/, '')
    else
      text
    end
  end

  it 'loads the official test suite XML without errors' do
    expect(doc.errors).to be_empty
  end

  describe 'Evaluating XML Test Scenarios' do
    doc.xpath('//group').each do |group|
      group_name = group['description'] || group['name'] || 'Unnamed Group'

      context "Group: #{group_name}" do
        group.xpath('./test').each do |test_node|
          test_name = test_node['name']
          inputfile = test_node['inputfile']
          expression_node = test_node.at_xpath('./expression')
          expr = expression_node&.text
          should_fail = expression_node && !expression_node['invalid'].nil?
          output_nodes = test_node.xpath('./output')

          it "evaluates test '#{test_name}' correctly" do
            skip 'No expression found' unless expr

            resource_payload = nil
            if inputfile
              fixture_file = File.expand_path("../fixtures/#{inputfile.sub(/\.xml\z/, '.json')}", __dir__)
              skip "Resource fixture '#{inputfile}' not available" unless File.exist?(fixture_file)

              resource_payload = File.read(fixture_file)
            end

            if should_fail
              expect do
                FHIRPathRuby.evaluate(expr, resource_payload || {})
              end.to raise_error(FHIRPathRuby::EvaluationError)
            else
              expected_outputs = output_nodes.map { |o| expected_value(o['type'], o.text) }

              result = FHIRPathRuby.evaluate(expr, resource_payload || {})
              actual_strings = Array(result).flatten.compact.map(&:to_s)

              expect(actual_strings).to match_array(expected_outputs)
            end
          end
        end
      end
    end
  end
end
