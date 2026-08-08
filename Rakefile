# frozen_string_literal: true

require 'bundler/gem_tasks'
require 'rspec/core/rake_task'
require 'rubocop/rake_task'

RSpec::Core::RakeTask.new(:spec)
RuboCop::RakeTask.new(:rubocop)

task default: %i[spec rubocop]

namespace :vendor do
  desc 'Rebuild lib/fhirpath_ruby/vendor/fhirpath.min.js from a published fhirpath npm version (default: latest)'
  task :update, [:version] do |_t, args|
    sh 'script/update_vendor.sh', (args[:version] || 'latest')
  end
end
