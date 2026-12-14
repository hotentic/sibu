$:.push File.expand_path("../lib", __FILE__)

require "sibu/version"

Gem::Specification.new do |s|
  s.name        = "sibu"
  s.version     = Sibu::VERSION
  s.authors     = ["Jean-Baptiste Vilain"]
  s.email       = ["jbvilain@gmail.com"]
  s.homepage    = "http://hotentic.com"
  s.summary     = "Sibu - A Site Builder for Ruby on Rails"
  s.description = "Sibu is an engine for Ruby on Rails that enables creation of static websites in a simple & wysiwyg way."
  s.license     = "MIT"
  s.required_ruby_version = ">= 3.2"

  s.files = Dir["{app,config,db,lib}/**/*", "MIT-LICENSE", "Rakefile", "README.md", "CHANGELOG.md"]

  s.add_dependency "rails", ">= 8.0", "< 9"
  s.add_dependency "pg", "~> 1.5"
  s.add_dependency "propshaft", ">= 1.0"
  s.add_dependency "shrine", "~> 3.6"
  s.add_dependency "image_processing", "~> 1.12"
  s.add_dependency "mini_magick", ">= 4.13", "< 6"
  s.add_dependency "marcel", ">= 1.0"
end
