# frozen_string_literal: true

require_relative 'fhirpath_ruby/version'
require_relative 'fhirpath_ruby/error'
require_relative 'fhirpath_ruby/configuration'
require_relative 'fhirpath_ruby/engine'
require_relative 'fhirpath_ruby/pool'

module FHIRPathRuby
  class << self
    def configuration
      @configuration ||= Configuration.new
    end

    def configure
      yield(configuration)
      reset_default_pool!
    end

    def default_pool
      @default_pool ||= Pool.new
    end

    def evaluate(expression, resource, environment = {})
      default_pool.evaluate(expression, resource, environment)
    end

    def reset_default_pool!
      @default_pool = nil
    end
  end
end
