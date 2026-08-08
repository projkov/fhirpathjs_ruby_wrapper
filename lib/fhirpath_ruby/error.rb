# frozen_string_literal: true

module FHIRPathRuby
  # Base error class for all errors raised by this gem.
  class Error < StandardError; end

  # Raised when the FHIRPath engine fails to evaluate an expression,
  # e.g. due to a parse error or a runtime error inside the JS engine.
  class EvaluationError < Error; end
end
