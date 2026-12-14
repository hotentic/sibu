module Sibu
  class SitesController < ApplicationController
    before_action :set_site, only: [:show, :edit, :update, :destroy, :duplicate]
    skip_before_action Rails.application.config.sibu[:auth_filter], only: [:show]

    def index
      @sites = sibu_admin? ? Sibu::Site.all : Sibu::Site.for_user(sibu_user)
      @sites = @sites.reorder(:name, :version)
    end

    def show
      @page = @site.page('')
      redirect_to site_page_path(@site.id, @page.id)
    end

    def new
      @site = Sibu::Site.new(user_id: sibu_user.id, version: Sibu::Site::DEFAULT_VERSION)
    end

    def create
      @site = Sibu::Site.new(site_params)
      if @site.save_and_init
        redirect_to sites_url, notice: "Le site a bien été créé."
      else
        flash.now[:alert] = "Une erreur s'est produite lors de la création du site."
        render :new, status: :unprocessable_entity
      end
    end

    def edit
    end

    def update
      if @site.update(site_params)
        @site.update_paths if @site.previous_changes.has_key?(:version)
        redirect_to sites_url, notice: "Le site a bien été mis à jour."
      else
        flash.now[:alert] = "Une erreur s'est produite lors de l'enregistrement du site."
        render :edit, status: :unprocessable_entity
      end
    end

    def destroy
      @site.destroy
      redirect_to sites_url, notice: "Le site a bien été supprimé."
    end

    def duplicate
      if @site.deep_copy.save
        redirect_to sites_url, notice: "Le site a bien été copié."
      else
        redirect_to sites_url, alert: "Une erreur s'est produite lors de la copie du site."
      end
    end

    private

    def set_site
      @site = Sibu::Site.find(params[:id])
      check_site_ownership!
    end

    def site_params
      params.require(:site).permit(:name, :domain, :site_template_id, :version, :user_id, :header_code, :footer_code,
                                   :primary_color, :secondary_color, :primary_font, :secondary_font, :editorial_categories_text)
    end
  end
end
