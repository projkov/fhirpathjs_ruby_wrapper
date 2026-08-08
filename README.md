# FHIRPathRuby

A native Ruby wrapper around the official JavaScript FHIRPath engine
([`fhirpath`](https://github.com/HL7/fhirpath.js)), embedded via
[`mini_racer`](https://github.com/rubyjs/mini_racer) (V8). It provides an
idiomatic, thread-safe, spec-compliant Ruby interface for evaluating
FHIRPath expressions against FHIR resources (R4/R5).

## Installation

Add this line to your application's Gemfile:

```ruby
gem "fhirpath_ruby"
```

And then execute:

```sh
bundle install
```

## Usage

```ruby
require "fhirpath_ruby"

patient = {
  resourceType: "Patient",
  name: [{ given: ["Alex"], family: "Smith" }]
}

FHIRPathRuby.evaluate("name.given", patient)
# => ["Alex"]
```

`evaluate` accepts a Hash or a raw JSON string as the resource, and an
optional Hash of `%variable` environment bindings:

```ruby
FHIRPathRuby.evaluate("%who", patient, who: "world")
# => ["world"]
```

### Configuration

```ruby
FHIRPathRuby.configure do |config|
  config.pool_size = 10
  config.pool_timeout = 2.0
end
```

Evaluations run against a pool of `MiniRacer::Context` instances managed by
`connection_pool`, so a single `FHIRPathRuby::Engine` is never shared
across threads concurrently.

## Development

```sh
bundle install
bundle exec rspec
```

### Updating the vendored fhirpath.js engine

The JS engine at
[lib/fhirpath_ruby/vendor/fhirpath.min.js](lib/fhirpath_ruby/vendor/fhirpath.min.js)
(currently `fhirpath` [`5.1.1`](lib/fhirpath_ruby/vendor/VERSION)) is a custom
esbuild bundle of the `fhirpath` npm package plus its R4 and R5 models,
exposing `fhirpath`, `fhirpath_r4_model`, and `fhirpath_r5_model` globals for
[`Engine`](lib/fhirpath_ruby/engine.rb). Requires Node.js/npm. To refresh it:

```sh
bundle exec rake vendor:update          # latest published version
bundle exec rake vendor:update[5.1.1]   # a specific version
```

This also refreshes the third-party
[LICENSE.md](lib/fhirpath_ruby/vendor/LICENSE.md). Run the test suite
afterwards to confirm nothing regressed before committing the update.

## License

The gem is available as open source under the terms of the
[MIT License](LICENSE).

This gem vendors the compiled [`fhirpath.js`](https://github.com/HL7/fhirpath.js)
engine, jointly developed by the Lister Hill National Center for Biomedical
Communications (LHNCBC/NLM) and Health Samurai, under its own BSD-style
license, reproduced in
[lib/fhirpath_ruby/vendor/LICENSE.md](lib/fhirpath_ruby/vendor/LICENSE.md).
