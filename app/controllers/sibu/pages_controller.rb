module Sibu
  class PagesController < ApplicationController
    before_action :set_page, only: [:edit, :update, :destroy, :duplicate, :edit_element, :update_element, :clone_element,
                                    :delete_element, :child_element, :new_section, :create_section, :edit_section,
                                    :update_section, :delete_section]
    before_action :set_site, only: [:index, :new, :create]
    before_action :set_edit_context, only: [:edit_element, :update_element, :clone_element, :delete_element,
                                            :child_element, :new_section, :create_section, :edit_section,
                                            :update_section, :delete_section]
    before_action :set_online, only: [:show, :edit]
    before_action :check_section, only: [:edit_element, :update_element, :clone_element, :delete_element,
                                         :child_element, :edit_section, :update_section, :delete_section]

    skip_before_action Rails.application.config.sibu[:auth_filter], only: [:show]

    PAGES_TABS = %w[pages editorial imported].freeze

    def index
      pages = @site.pages.order(:created_at).to_a
      @tabs = {
        'pages' => pages.reject { |p| p.editorial? || p.imported? },
        'editorial' => pages.select(&:editorial?).sort_by { |p| [p.published_at ? 1 : 0, p.published_at || p.created_at] }.reverse,
        'imported' => pages.select { |p| !p.editorial? && p.imported? }
      }
      @tab = PAGES_TABS.include?(params[:tab]) ? params[:tab] : 'pages'
      @pages = @tabs[@tab]
    end

    def show
      return_code = :ok
      if params[:site_id].blank?
        @page = Sibu::Page.lookup(request.host, params[:path])
        if @page&.publicly_visible?
          @query_path = params[:path][@page.path.length + 1..-1] unless @page.path.blank?
          @query_params = query_params
          @site = @page.site
          @links = @site.pages_path_by_id
          view_template = 'show'
        else
          @site = Sibu::Site.where(domain: request.host).first
          view_template = Rails.application.config.sibu[:not_found]
          return_code = :not_found
        end
      else
        @site = Sibu::Site.find(params[:site_id])
        @page = Sibu::Page.find(params[:id])
        @links = @site.pages_path_by_id
        @query_path = params[:path]
        @query_params = query_params
        view_template = 'show'
      end

      expires_in(conf[:http_cache], public: !public_session?) if @online && conf[:http_cache] && return_code == :ok
      render view_template, layout: 'sibu/site', status: return_code
    end

    def new
      @page = Sibu::Page.new(site_id: @site.id, source: 'Saisie manuelle')
      if params[:kind] == Sibu::Page::EDITORIAL
        @page.kind = Sibu::Page::EDITORIAL
        @page.template = Sibu::Page.editorial_conf[:templates]&.keys&.first
      end
    end

    def create
      @page = @site.pages.new(page_params.except(:site_id))
      if @page.save_and_init
        redirect_to pages_list_url(@page), notice: "La page a bien été créée."
      else
        flash.now[:alert] = "Une erreur s'est produite lors de la création de la page."
        render :new, status: :unprocessable_entity
      end
    end

    def edit
    end

    def update
      if @page.update(page_params.except(:kind))
        redirect_to pages_list_url(@page), notice: "La page a bien été mise à jour."
      else
        flash.now[:alert] = "Une erreur s'est produite lors de l'enregistrement de la page."
        render :edit, status: :unprocessable_entity
      end
    end

    def destroy
      if @page.destroy
        redirect_to pages_list_url(@page), notice: "La page a bien été supprimée."
      else
        redirect_to pages_list_url(@page), alert: "Une erreur s'est produite lors de la suppression de la page."
      end
    end

    def duplicate
      new_page = @page.deep_copy
      if new_page.save
        redirect_to pages_list_url(@page), notice: "La page a bien été copiée."
      else
        redirect_to pages_list_url(@page), alert: "Une erreur s'est produite lors de la copie de la page."
      end
    end

    def edit_content
      @page = Sibu::Page.find(params[:page_id])
      @site = Sibu::Site.includes(:pages).find(@page.site_id) if @page
      @links = @site.pages_path_by_id if @site
      @edit_section = params[:edit_section]
      render :edit_content, layout: 'sibu/edit_content'
    end

    def edit_element
      @content_type = params[:content_type]
      @links = @site.pages_path_by_id if @site
      @element = template_defaults.merge(@entity.element(*@section_id.split('|'), *@element_id.split('|')))
      @repeat = params[:repeat] == 'true'
      @children = params[:children] == 'true'
      @size = params[:size].blank? ? :medium : params[:size].to_sym
    end

    def update_element
      ids = (@section_id.split('|') + @element_id.split('|')).uniq[0...-1]
      @updated = @entity.update_element(*ids, element_params)
      @refresh = params[:refresh]
    end

    def clone_element
      @cloned = @entity.clone_element(*@section_id.split('|'), *@element_id.split('|'))
    end

    def delete_element
      @deleted = @entity.delete_element(*@section_id.split('|'), *@element_id.split('|'))
    end

    def child_element
      @added = @entity.child_element(*@section_id.split('|'), *@element_id.split('|'))
    end

    def new_section
      page = Sibu::Page.find(params[:id])
      @page = Page.new(id: page.id, sections: [])
      @site = Sibu::Site.includes(:pages).find(page.site_id)
      @after = params[:after]
      @links = @site.pages_path_by_id

      @site.site_template.available_sections.each do |t|
        template_defaults = @site.site_template.templates ? (@site.site_template.templates[t["template"]] || {}) : {}
        @page.sections << template_defaults.merge(t).to_h
      end
    end

    def create_section
      @created = @entity.create_section(*@section_id.split('|'), params[:after], section_params)
      if @created
        redirect_to site_page_edit_content_url(@entity.site_id, @entity.id), notice: "Le bloc a bien été créé."
      else
        redirect_to site_page_edit_content_url(@entity.site_id, @entity.id), alert: "Une erreur s'est produite lors de l'enregistrement."
      end
    end

    def edit_section
      @section = @entity.section(params[:section_id])
    end

    def update_section
      @entity.section(params[:section_id]).merge!(section_params.to_h)
      @updated = @entity.save
    end

    def delete_section
      @deleted = @entity.delete_section(*@section_id.split('|'))
    end

    private

    def set_page
      @page = Sibu::Page.find(params[:id])
      @site = Sibu::Site.includes(:pages).find(@page.site_id) if @page
      check_site_ownership!
    end

    def set_site
      @site = Sibu::Site.find(params[:site_id])
      check_site_ownership!
    end

    def set_edit_context
      @entity_type = params[:entity]
      @section_id = params[:section_id]
      @element_id = params[:element_id]
      @entity = @entity_type == 'site' ? @site : @page
    end

    def set_online
      @online = request.host != conf[:host]
    end

    def page_params
      params.require(:page).permit(:name, :path, :source, :is_home, :title, :description, :keywords,
                                   :header_code, :footer_code, :site_id, :kind, :template, :published_at,
                                   :main_category, secondary_categories: [])
    end

    def pages_list_url(page)
      site_pages_url(page.site_id, tab: (page.editorial? ? 'editorial' : nil))
    end

    def template_defaults
      defaults = JSON.parse(params[:defaults].presence || "{}")
      defaults.is_a?(Hash) ? defaults.slice("text", "value", "target") : {}
    rescue JSON::ParserError
      {}
    end

    def element_params
      params.require(:element).permit!
    end

    def section_params
      params.require(:section).permit!
    end

    def query_params
      request.query_parameters.except("controller", "action", "path")
    end

    def check_section
      section_id = params[:section_id]
      unless @entity && @entity.has_section?(section_id)
        redirect_to sites_url, alert: "L'opération n'a pas pu aboutir."
      end
    end

  end
end
