# frozen_string_literal: true

require 'connection_pool'

module FHIRPathRuby
  class Pool
    def initialize(size: FHIRPathRuby.configuration.pool_size, timeout: FHIRPathRuby.configuration.pool_timeout)
      @pool = ConnectionPool.new(size: size, timeout: timeout) do
        Engine.new
      end
    end

    def evaluate(expression, resource, environment = {})
      @pool.with do |engine|
        engine.evaluate(expression, resource, environment)
      end
    end
  end
end
