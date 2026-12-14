module Sibu
  class Engine < ::Rails::Engine
    isolate_namespace Sibu

    initializer "sibu.decorators" do |app|
      Rails.autoloaders.main.ignore(app.root.join("app/decorators"))
    end

    config.to_prepare do
      Dir.glob(Rails.root.join("app/decorators/**/*_decorator*.rb")).sort.each do |decorator|
        load decorator
      end
    end
  end
end
