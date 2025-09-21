require_relative 'lib/rails_bdd_converter/version'

Gem::Specification.new do |spec|
  spec.name          = "rails_bdd_converter"
  spec.version       = RailsBddConverter::VERSION
  spec.authors       = ["BDD Converter Team"]
  spec.email         = ["support@rails-bdd-converter.com"]

  spec.summary       = %q{Generate Rails apps with BDD/TDD and convert to iOS}
  spec.description   = %q{A powerful Ruby gem that generates complete Rails applications using BDD/TDD principles and converts them to native iOS applications with SwiftUI}
  spec.homepage      = "https://github.com/yourusername/rails-bdd-ios-converter"
  spec.license       = "MIT"
  spec.required_ruby_version = Gem::Requirement.new(">= 2.7.0")

  spec.metadata["allowed_push_host"] = "https://rubygems.org"
  spec.metadata["homepage_uri"] = spec.homepage
  spec.metadata["source_code_uri"] = "https://github.com/yourusername/rails-bdd-ios-converter"
  spec.metadata["changelog_uri"] = "https://github.com/yourusername/rails-bdd-ios-converter/blob/main/CHANGELOG.md"

  # Specify which files should be added to the gem
  spec.files = Dir.chdir(File.expand_path('..', __FILE__)) do
    `git ls-files -z`.split("\x0").reject { |f| f.match(%r{^(test|spec|features)/}) }
  end
  spec.bindir        = "bin"
  spec.executables   = ["rails-bdd-generator", "rails-to-ios", "rails-bdd-fullstack"]
  spec.require_paths = ["lib"]

  # Dependencies
  spec.add_dependency "rails", ">= 7.0"
  spec.add_dependency "thor", "~> 1.0"
  spec.add_dependency "activesupport", ">= 7.0"

  # Development dependencies
  spec.add_development_dependency "bundler", "~> 2.0"
  spec.add_development_dependency "rake", "~> 13.0"
  spec.add_development_dependency "rspec", "~> 3.0"
  spec.add_development_dependency "cucumber", "~> 8.0"
  spec.add_development_dependency "pry", "~> 0.14"
  spec.add_development_dependency "simplecov", "~> 0.21"
end