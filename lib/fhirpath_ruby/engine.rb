# frozen_string_literal: true

require 'mini_racer'
require 'json'

module FHIRPathRuby
  class Engine
    VENDOR_PATH = File.expand_path('vendor', __dir__)

    def initialize
      @context = MiniRacer::Context.new
      load_bundle
    end

    def evaluate(expression, resource, environment = {})
      resource_json = resource.is_a?(String) ? resource : resource.to_json
      env_json = environment.to_json

      # Build invocation script safely escaping inputs via JSON serialization
      script = <<~JS
        (function() {
          var resource = #{resource_json};
          var path = #{expression.to_json};
          var env = #{env_json};

          if (typeof fhirpath === 'undefined') {
            throw new Error("FHIRPath engine library not initialized.");
          }

          return fhirpath.evaluate(resource, path, env);
        })();
      JS

      raw_result = @context.eval(script)
      cast_result(raw_result)
    rescue MiniRacer::RuntimeError => e
      raise FHIRPathRuby::EvaluationError, "FHIRPath evaluation failed: #{e.message}"
    end

    private

    def load_bundle
      bundle_path = File.join(VENDOR_PATH, 'fhirpath.min.js')
      raise FHIRPathRuby::Error, "Missing required vendor bundle: #{bundle_path}" unless File.exist?(bundle_path)

      js_code = File.read(bundle_path)
      @context.eval(js_code)
    end

    def cast_result(result)
      case result
      when Array
        result.map { |item| cast_result(item) }
      when Hash
        result.transform_keys(&:to_sym)
      else
        result
      end
    end
  end
end
