# frozen_string_literal: true

require_relative "lib/hunter/version"

Gem::Specification.new do |spec|
  spec.name = "hunter"
  spec.version = Hunter::VERSION
  spec.summary = "My own library, grown while walking the Ruby roadmap."
  spec.authors = ["Hunter"]
  spec.license = "MIT"
  spec.required_ruby_version = ">= 3.3"
  spec.files = Dir["lib/**/*.rb"]
end
