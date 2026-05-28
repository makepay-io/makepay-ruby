require_relative "lib/makepay/version"

Gem::Specification.new do |spec|
  spec.name = "makepay"
  spec.version = MakePay::VERSION
  spec.authors = ["MakePay"]
  spec.email = ["info@makepay.io"]

  spec.summary = "Ruby client for MakePay checkout sessions and webhook verification."
  spec.description = "Dependency-light Ruby helpers for creating MakePay checkout sessions, inspecting payments, and verifying webhooks."
  spec.homepage = "https://github.com/makecryptoio/makepay-ruby"
  spec.license = "MIT"
  spec.required_ruby_version = ">= 2.7"

  spec.metadata["homepage_uri"] = spec.homepage
  spec.metadata["source_code_uri"] = spec.homepage
  spec.metadata["changelog_uri"] = "#{spec.homepage}/blob/main/CHANGELOG.md"
  spec.metadata["rubygems_mfa_required"] = "true"

  spec.files = Dir["lib/**/*.rb", "README.md", "LICENSE", "CHANGELOG.md"]
  spec.require_paths = ["lib"]

  spec.add_development_dependency "minitest", "~> 5.25"
  spec.add_development_dependency "rake", "~> 13.2"
end
