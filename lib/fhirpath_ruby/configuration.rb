# frozen_string_literal: true

module FHIRPathRuby
  class Configuration
    attr_accessor :pool_size, :pool_timeout, :default_fhir_version

    def initialize
      @pool_size = 5
      @pool_timeout = 5.0
      @default_fhir_version = :r4
    end
  end
end
