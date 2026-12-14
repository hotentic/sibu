module Sibu
  class Page < ApplicationRecord
    include Sibu::SectionsConcern

    belongs_to :site, :class_name => 'Sibu::Site'

    store :custom_data, accessors: [:header_code, :footer_code], coder: JSON
    store :metadata, accessors: [:title, :description, :keywords, :source, :external_id, :is_home], coder: JSON

    EDITORIAL = 'editorial'

    before_save :update_path
    validates_presence_of :name, :site
    validates :kind, inclusion: {in: [EDITORIAL]}, allow_nil: true

    scope :editorial, -> { where(kind: EDITORIAL) }
    scope :published, ->(at = Time.current) { where(published_at: ..at) }
    scope :in_category, ->(category) { where("sibu_pages.categories @> ?", [category].to_json) }
    scope :latest, -> { order(published_at: :desc, id: :desc) }

    def self.editorial_conf
      Rails.application.config.sibu[:editorial] || {}
    end

    def self.related_to(page, limit = 3)
      candidates = page.site.pages.editorial.published.where.not(id: page.id)
      same_category = page.main_category ? candidates.in_category(page.main_category).latest.limit(limit).to_a : []
      others = limit > same_category.length ? candidates.where.not(id: same_category.map(&:id)).latest.limit(limit - same_category.length).to_a : []
      same_category + others
    end

    def self.lookup(domain_name, page_query)
      page_path = (page_query || '').strip.split('?')[0]
      if page_path.blank?
        joins(:site).where("sibu_sites.domain = ? AND COALESCE(sibu_pages.path, '') = ''", domain_name).first
      else
        paths = page_path.split('/').inject([]) {|p, s| p << (p.length == 0 ? s : "#{p[-1]}/#{s}")}
        joins(:site).where("sibu_sites.domain = ? AND COALESCE(sibu_pages.path, '') IN (?)", domain_name, paths)
            .order(path: :desc)
            .first
      end
    end

    def save_and_init
      if valid?
        if editorial?
          default_sections = self.class.editorial_conf[:sections]
          self.sections = (default_sections.respond_to?(:call) ? default_sections.call(self) : default_sections).deep_dup || []
        else
          template_defaults = site.site_template.pages&.first
          self.sections = template_defaults["sections"] if template_defaults
        end
      end
      save
    end

    def update_path(force_update = false)
      prefix = site.version == Sibu::Site::DEFAULT_VERSION ? '' : "#{site.version}/"
      if is_home == 'true'
        self.path = prefix
      elsif self.path.blank? || force_update
        self.path = "#{prefix}#{editorial_path_prefix}#{name.parameterize}"
      end
    end

    def editorial?
      kind == EDITORIAL
    end

    def published?(at = Time.current)
      published_at.present? && published_at <= at
    end

    def publication_status
      if published_at.blank?
        :draft
      elsif published?
        :published
      else
        :scheduled
      end
    end

    def publicly_visible?
      !editorial? || published?
    end

    def imported?
      external_id.present?
    end

    def main_category
      categories.first
    end

    def main_category=(category)
      self.categories = [category.presence, *secondary_categories].compact.uniq
    end

    def secondary_categories
      categories.drop(1)
    end

    def secondary_categories=(secondary)
      self.categories = [main_category, *Array(secondary).compact_blank].compact.uniq
    end

    def site_template
      site.site_template
    end

    def deep_copy
      new_page = deep_dup
      new_page.name = name + ' - copie'
      if editorial?
        new_page.path = nil
        new_page.published_at = nil
      end
      new_page
    end

    def update_templates(sections_templates)
      sections.each do |s|
        s["template"] = sections_templates[s["id"]]
      end
      save
    end

    def reorder_sections(*ordered_ids)
      if ordered_ids.length == sections.length
        self.sections = ordered_ids.map {|section_id| sections.find {|sec| sec["id"] == section_id}}
        save
      end
    end

    def home?
      is_home == 'true' || is_home == '1'
    end

    private

    def editorial_path_prefix
      editorial_path = self.class.editorial_conf[:path] if editorial?
      editorial_path.present? ? "#{editorial_path}/" : ''
    end
  end
end
