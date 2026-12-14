require "test_helper"

class PageEditorialTest < ActiveSupport::TestCase
  setup do
    @site = sibu_sites(:site_one)
  end

  def editorial(name, published_at: nil, categories: [])
    @site.pages.create!(name: name, kind: Sibu::Page::EDITORIAL, published_at: published_at, categories: categories)
  end

  def with_editorial_conf(conf)
    original = Rails.application.config.sibu
    Rails.application.config.sibu = original.merge(editorial: conf)
    yield
  ensure
    Rails.application.config.sibu = original
  end

  test "gives a publication status from the publication date" do
    assert_equal :draft, editorial("Brouillon").publication_status
    assert_equal :scheduled, editorial("Programmé", published_at: 1.day.from_now).publication_status
    assert_equal :published, editorial("Publié", published_at: 1.day.ago).publication_status
  end

  test "keeps standard pages publicly visible" do
    assert sibu_pages(:page_one).publicly_visible?
    assert_not editorial("Brouillon").publicly_visible?
    assert editorial("Publié", published_at: 1.minute.ago).publicly_visible?
  end

  test "lists published editorial contents from the latest" do
    older = editorial("Ancien", published_at: 3.days.ago)
    newer = editorial("Récent", published_at: 1.day.ago)
    editorial("Brouillon")
    editorial("Programmé", published_at: 1.day.from_now)

    assert_equal [newer, older], @site.pages.editorial.published.latest.to_a
  end

  test "filters editorial contents by category" do
    port = editorial("Port", published_at: 1.day.ago, categories: %w[port travaux])
    editorial("Aquaparc", published_at: 1.day.ago, categories: %w[aquaparc])

    assert_equal [port], @site.pages.editorial.in_category("travaux").to_a
  end

  test "lists related contents of the same main category first" do
    page = editorial("Page", published_at: 5.days.ago, categories: %w[port])
    same_category = editorial("Même catégorie", published_at: 4.days.ago, categories: %w[port])
    latest = editorial("Plus récent", published_at: 1.day.ago, categories: %w[aquaparc])
    editorial("Plus ancien", published_at: 10.days.ago, categories: %w[aquaparc])

    assert_equal [same_category, latest], Sibu::Page.related_to(page, 2)
  end

  test "stores the main category first" do
    page = Sibu::Page.new(main_category: "port", secondary_categories: ["", "travaux", "port"])

    assert_equal %w[port travaux], page.categories
    page.main_category = "travaux"
    assert_equal %w[travaux], page.categories
  end

  test "generates editorial paths under the configured prefix" do
    with_editorial_conf(path: "actualites") do
      assert_equal "actualites/le-port-fait-peau-neuve", editorial("Le port fait peau neuve").path
      assert_equal "page-standard", @site.pages.create!(name: "Page standard").path
    end
  end

  test "initializes editorial contents with the configured sections" do
    sections = [{"id" => "editorial_header", "category" => "editorial", "template" => "header"}]

    with_editorial_conf(sections: ->(page) { sections.map { |s| s.merge("template" => page.template) } }) do
      page = Sibu::Page.new(site: @site, name: "Nouveau", kind: Sibu::Page::EDITORIAL, template: "full")
      page.save_and_init

      assert_equal [sections.first.merge("template" => "full")], page.reload.sections
    end
  end

  test "copies editorial contents as drafts with their own path" do
    page = editorial("Publié", published_at: 1.day.ago)
    copy = page.deep_copy
    copy.save!

    assert_nil copy.published_at
    assert_equal "publie-copie", copy.path
  end

  test "uses the site editorial categories, or the configured ones" do
    with_editorial_conf(categories: ["Port de plaisance"]) do
      assert_equal({"port-de-plaisance" => "Port de plaisance"}, @site.editorial_categories)

      @site.editorial_categories_text = "Aquaparc\r\n\r\nEn images\nAquaparc"
      assert_equal({"aquaparc" => "Aquaparc", "en-images" => "En images"}, @site.editorial_categories)
    end
  end
end
