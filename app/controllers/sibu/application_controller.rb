module Sibu
  class ApplicationController < ActionController::Base
    protect_from_forgery with: :exception
    before_action Rails.application.config.sibu[:auth_filter]

    helper ::SibuCustomHelper if Object.const_defined?(:SibuCustomHelper)
    helper_method :conf, :sibu_user, :public_session?

    def conf
      Rails.application.config.sibu
    end

    def sibu_user
      send(conf[:current_user])
    end

    def public_session?
      conf.fetch(:public_session, true)
    end

    def sibu_admin?
      conf[:admin_filter].present? && conf[:admin_filter].call(sibu_user)
    end

    def check_site_ownership!
      return unless conf[:multi_user]
      return if @site.nil? || @site.user_id == sibu_user.id || sibu_admin?

      redirect_to sites_url, alert: "Vous n'êtes pas autorisé(e) à consulter cette page."
    end
  end
end
