class DummyUser
  attr_accessor :id

  def initialize(id)
    @id = id
  end
end

DEFAULT_USER = DummyUser.new(1)

Rails.application.config.to_prepare do
  Sibu::ApplicationController.class_eval do
    def dummy_auth
    end

    def dummy_user
      DEFAULT_USER
    end
  end
end

Rails.application.config.sibu = {
    title: 'Sibu test site',
    stylesheet: 'application',
    javascript: 'application',
    top_panel: 'shared/top_panel',
    content_panel: 'shared/content_panel',
    bottom_panel: 'shared/bottom_panel',
    auth_filter: :dummy_auth,
    current_user: :dummy_user,
    admin_filter: Proc.new { |usr| true },
    host: 'localhost',
    not_found: 'shared/not_found',
    images: {large: 1024, medium: 640, small: 320}
}
