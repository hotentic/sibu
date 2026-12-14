# Sibu
Sibu is an engine to build websites. It focuses on :
- Maintaining a simple data model, so it can be exported & imported in many formats
- Increasing the productivity of web developers by using a Domain Specific Language for page edition
- Providing non-technical users with a simple and accessible site administration interface

## Usage
Sibu is a Ruby on Rails engine (Rails 8+, PostgreSQL, Propshaft). Its setup requires a host Ruby on Rails application, that can be created via :

`rails new my_app`

## Installation
Add this line to your application's Gemfile:

```ruby
gem 'sibu'
```

And then execute:
```bash
$ bundle
```

Or install it yourself as:
```bash
$ gem install sibu
```

Once the installation is complete, make sure that you copy the database migrations to your application :
```bash
rake sibu:install:migrations
```

And finally run the migrations to update your database model :
```bash
rake db:migrate
```

## Configuration
Configuration is provided via the `sibu` key of the Rails application configuration. Typically, this would be done in a `sibu.rb` file in the `config/initializers` folder of your Rails application.
The example below lists the configuration options available :
```ruby
Rails.application.config.sibu = {

  # Title metatag of the admin interface
  title: 'My website administration',

  # Stylesheet to use to style the admin interface
  stylesheet: 'my_user_css',

  # Javascript to include in the admin interface
  javascript: 'my_user_js',

  # Path to the admin interface header partial
  top_panel: 'shared/user/top_panel',

  # Path to the main content edition partial - must include a yield to delegate content display to the Sibu engine
  content_panel: 'shared/user/content_panel',

  # Path to the admin interface footer partial
  bottom_panel: 'shared/user/bottom_panel',

  # Name of the method that will be used to authenticate admin users - this method must be available to Sibu controllers
  auth_filter: :authenticate_user!,

  # Name of the method that will retrieve the current user - this method must be available to Sibu controllers
  current_user: 'current_user',

  # A flag to indicate that the Sibu instance should offer a separate environment for each user
  multi_user: true,

  # A proc to identify super-admin users in a multi-users setup (optional)
  admin_filter: Proc.new {|usr| usr.is_admin},

  # When active, users will be able to override the colors and fonts of the sites templates (optional)
  # The selected values are exposed on published pages as CSS custom properties :
  # --sibu-primary-color, --sibu-secondary-color, --sibu-primary-font, --sibu-secondary-font
  custom_styles: true,

  # Lists of colors and fonts available for sites templates customization - Only used when custom_styles is set to true (optional)
  primary_colors: ['#23527c', '#00B1BF', '#BECD00'],
  secondary_colors: ['#E2007A', '#aaaaa1', '#be6432'],
  primary_fonts: ['Intro', 'Lato', 'SourceSansPro'],
  secondary_fonts: ['Aleo', 'Bodoni', 'Cinzel'],

  # The domain name that will host the admin interface (should be different from the website domain name)
  host: 'localhost',

  # A partial for 404 error pages
  not_found: 'shared/templates/not_found',

  # Dimensions of the images to use in the website - Uploaded images will be automatically resized in the provided formats
  images: {large: 1600, medium: 800, small: 320},

  # Versions available for the created websites
  versions: [['Français', 'fr'], ['Anglais', 'en']],

  # Render the CSRF meta tags on published pages, which starts a session (optional, defaults to true)
  # Set to false to serve published pages without session cookie, so that they can be stored by shared caches
  public_session: true,

  # Lifetime of the HTTP cache of published pages (optional, disabled by default)
  # The cache is private (browser only) when public_session is enabled, and public otherwise
  http_cache: 5.minutes,

  # Maximum size of uploaded documents, in megabytes (optional, defaults to 10)
  max_doc_size: 10,

  # A proc to override the default ordering of the sections when editing content (optional)
  sections_ordering: Proc.new {|sections| sections.sort_by {|s| SECTIONS_TABS.index(s['category'])}},

  # Editorial contents (optional, see below)
  editorial: {
    path: 'news',
    templates: {'full' => 'Full page', 'gallery' => 'Photo report'},
    categories: ['Events', 'Works'],
    sections: ->(page) { [{"id" => "editorial_header", "category" => "editorial", "template" => "header"}] }
  }
}
```

## Editorial contents
An editorial content (news, article...) is a page with the `editorial` kind, edited like any other page, plus:
- a publication date (`published_at`) : without date the content is a draft, with a future date it is scheduled. Drafts and
  scheduled contents are not served on the published site, but can be previewed in the back-office ;
- categories (`categories`, the first one being the main category), chosen in the list set in the site settings
  (or in the `categories` configuration key when the site has none) ;
- a template (`template`), chosen among the `templates` configuration key, that the site template uses to lay the content out.

When the `editorial` configuration key is set, the back-office lists editorial contents in their own tab, and creates them
under the `path` prefix, with the sections returned by `sections` (an array, or a proc receiving the new page).

Site templates can list them with the page scopes : `site.pages.editorial.published.latest.limit(3)`,
`.in_category('works')`, and `Sibu::Page.related_to(page, 3)` (same main category first, then the latest ones).


## Host application hooks
- `SibuCustomHelper` : when defined in the host application, this helper is made available to the site templates.
- `app/decorators/**/*_decorator.rb` : these files are ignored by the autoloader and loaded on each code reload, so that they can reopen Sibu (or any other engine) classes.

## Uploaded files
Images and documents are stored with [Shrine](https://shrinerb.com) in the `public/uploads` and `public/documents` folders of the host application.
Images are resized in the formats listed in the `images` configuration key (SVG files are kept as is).

## Development
```bash
bundle install
RAILS_ENV=test bin/rails app:db:create app:db:migrate
bundle exec rake test
```
The test suite runs against a PostgreSQL database (see `test/dummy/config/database.yml`, which can be configured with the `PGHOST`, `PGUSER` and `PGPASSWORD` environment variables).

## Contributing
Contribution directions go here.

## License
The gem is available as open source under the terms of the [MIT License](http://opensource.org/licenses/MIT).
