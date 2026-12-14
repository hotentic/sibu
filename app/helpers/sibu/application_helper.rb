module Sibu
  module ApplicationHelper
    def optional_stylesheet_link_tag(name, **options)
      stylesheet_link_tag(name, **options) if asset_available?("#{name}.css")
    end

    def optional_javascript_include_tag(name, **options)
      javascript_include_tag(name, **options) if asset_available?("#{name}.js")
    end

    PUBLICATION_STATUSES = {draft: 'Brouillon', scheduled: 'Programmé', published: 'Publié'}.freeze

    def editorial_enabled?
      Sibu::Page.editorial_conf.present?
    end

    def pages_tabs
      tabs = {'pages' => 'Pages'}
      tabs['editorial'] = 'Contenus éditoriaux' if editorial_enabled? || @tabs['editorial'].any?
      tabs['imported'] = 'Pages importées' if @tabs['imported'].any?
      tabs
    end

    def publication_status_label(page)
      label = PUBLICATION_STATUSES[page.publication_status]
      page.published_at ? "#{label} le #{l(page.published_at, format: '%d/%m/%Y %H:%M')}" : label
    end

    def editorial_templates
      (Sibu::Page.editorial_conf[:templates] || {}).invert
    end

    def editorial_template_label(template)
      Sibu::Page.editorial_conf.dig(:templates, template) || template
    end

    private

    def asset_available?(logical_path)
      Rails.application.assets.load_path.find(logical_path).present?
    end
  end
end
