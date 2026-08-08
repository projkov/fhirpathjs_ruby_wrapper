# frozen_string_literal: true

require_relative 'lib/fhirpath_ruby/version'

Gem::Specification.new do |spec|
  spec.name          = 'fhirpath_ruby'
  spec.version       = FHIRPathRuby::VERSION
  spec.authors       = ['Pavel Rozhkov']
  spec.email         = ['prozskov@gmail.com', 'pavel.r@beda.software']

  spec.summary       = 'Ruby wrapper for the HL7 fhirpath.js evaluation engine.'
  spec.description   = 'Executes FHIRPath queries against FHIR resources inside an embedded V8 engine.'
  spec.homepage      = 'https://github.com/projkov/fhirpathjs_ruby_wrapper'
  spec.license       = 'MIT'
  spec.required_ruby_version = '>= 3.0.0'

  spec.files         = Dir.glob('{lib,vendor}/**/*') + %w[README.md LICENSE]
  spec.require_paths = ['lib']

  spec.add_dependency 'connection_pool', '~> 2.4'
  spec.add_dependency 'json', '>= 2.0'
  spec.add_dependency 'mini_racer', '~> 0.8.0'

  spec.add_development_dependency 'bundler', '>= 2.0'
  spec.add_development_dependency 'nokogiri', '~> 1.15'
  spec.add_development_dependency 'rake', '~> 13.0'
  spec.add_development_dependency 'rspec', '~> 3.12'
  spec.add_development_dependency 'rubocop', '~> 1.79'
  spec.add_development_dependency 'rubocop-rspec', '~> 3.0'
end
