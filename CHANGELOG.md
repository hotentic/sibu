# Changelog

## 2.0.1

### Fixes
- Checkboxes and radio buttons of the back-office forms keep their own size instead of being stretched to the field width.
- The home page checkbox of the page settings is wrapped in its label.

## 2.0.0

### Breaking changes
- Requires Ruby 3.2+, Rails 8+ and Propshaft. The Sprockets manifest and the `dartsass-rails` dependency are removed.
- Custom styles are no longer compiled into a stylesheet per site (`Sibu::DynamicStyle`, `Site#style_url` and the `style` attachment are removed). When `custom_styles` is enabled, the site colors and fonts are exposed as CSS custom properties (`--sibu-primary-color`, `--sibu-secondary-color`, `--sibu-primary-font`, `--sibu-secondary-font`) that the site templates can use.
- The bundled tarteaucitron cookie banner and the Google Analytics (Universal Analytics) integration are removed, as well as the `analytics_id` site setting. Consent and audience tools can be added through the site header and footer code.
- Unauthorized or invalid back-office operations now redirect to the sites list of the engine instead of the host application root.
- Strong parameters are enforced for sites, pages, images and documents.
- Host decorators (`app/decorators/**/*_decorator.rb`) are now ignored by the autoloader and loaded with `load`, instead of `require_dependency`.

### Fixes
- Shrine storages are resolved from `Rails.public_path` instead of the current working directory.
- Resized images keep their file extension and are named after the original file (`<name>-<size>-<token>.<ext>`). SVG files are no longer processed by ImageMagick : their original file is used for every size. MIME types are detected from the file content.
- Uploaded documents are named after the original file.
- Updating an element keeps its nested elements (ex: an image and a title nested in a link).
- Creating a page initializes its sections from the default page of the site template, and no longer fails when the template has no default page.
- Sections templates are listed in a stable order.
- The sites list no longer fails when no `admin_filter` is configured.
- Duplicating a site renames the copy even when the site has no page.
- The current user is available in Sibu views without patching `Sibu::ApplicationHelper`.
- The back-office scripts no longer require jQuery.
- Internal links are resolved without a database query per link.

### Features
- Published pages render the `lang` attribute, the canonical URL and Open Graph tags. A `title` content block set by the site template overrides the page title, and a `head` content block is available.
- Optional HTTP cache of published pages (`http_cache` configuration key). It is private (browser only) by default, and public when published pages are served without session.
- Optional `public_session: false` setting to serve published pages without CSRF meta tags nor session cookie.
- The site template stylesheet and javascript, and the back-office `stylesheet` / `javascript` assets, are optional : they are included only when present in the asset load path.
- Site templates can declare the default content of text, paragraph and link elements (`default:` option, ex: `s.p('about', default: "...")`, `s.link('contact', default: {text: "Contact", value: "/contact"})`). It is rendered until the element is edited, and prefills the edition panel.
- New migration adding lookup indexes on sites domains, pages paths and media owners (run `bin/rails sibu:install:migrations`).
- Editorial contents : pages with the `editorial` kind, a publication date (drafts and scheduled contents are not published),
  categories and a template, listed in their own back-office tab (`editorial` configuration key, new migration adding
  `kind`, `published_at` and `categories` to pages). See the README.
- Pages created by an import (with an `external_id`, ex: Apidae objects) are listed in their own back-office tab.

## Upgrading from 1.x
1. Update the Gemfile (`gem "sibu", "~> 2.0"`) and make sure the host application uses Propshaft.
2. Install and run the new migration : `bin/rails sibu:install:migrations db:migrate`.
3. If `custom_styles` is enabled, update the site templates stylesheets to use the CSS custom properties listed above.
4. If the site template uses the `analytics_id` setting, move the analytics code to the site header code.

Existing uploaded files and the URLs stored in pages sections are not modified.
