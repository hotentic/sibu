require "test_helper"

class EditorialContentTest < ActionDispatch::IntegrationTest
  EDITORIAL_CONF = {
    path: "actualites",
    templates: {"full" => "Pleine page", "framed" => "Visuel encadré"},
    categories: ["Port de plaisance", "Travaux"]
  }.freeze

  setup do
    @site = sibu_sites(:site_one)
  end

  def editorial(name, published_at: nil)
    @site.pages.create!(name: name, kind: Sibu::Page::EDITORIAL, published_at: published_at, categories: ["port-de-plaisance"], sections: [])
  end

  test "serves published editorial contents only" do
    published = editorial("Publié", published_at: 1.day.ago)
    draft = editorial("Brouillon")
    scheduled = editorial("Programmé", published_at: 1.day.from_now)

    get published_url("/#{published.path}")
    assert_response :success

    [draft, scheduled].each do |page|
      get published_url("/#{page.path}")
      assert_response :not_found
    end
  end

  test "previews drafts in the back-office" do
    draft = editorial("Brouillon")

    get admin_url("/sites/#{@site.id}/pages/#{draft.id}")

    assert_response :success
  end

  test "lists editorial contents in their own tab" do
    with_sibu_config(editorial: EDITORIAL_CONF) do
      editorial("Le port fait peau neuve", published_at: 1.day.ago)

      get admin_url("/sites/#{@site.id}/pages")
      assert_select ".sibu_tabs a", /Contenus éditoriaux \(1\)/
      assert_no_match "Le port fait peau neuve", response.body

      get admin_url("/sites/#{@site.id}/pages?tab=editorial")
      assert_select "td", "Le port fait peau neuve"
      assert_select "td .sibu_status--published", /Publié le/
      assert_select "td", "Port de plaisance"
    end
  end

  test "hides the editorial tab when editorial contents are not configured" do
    get admin_url("/sites/#{@site.id}/pages")

    assert_select ".sibu_tabs a", count: 1
    assert_no_match "Créer un contenu éditorial", response.body
  end

  test "creates an editorial content as a draft" do
    with_sibu_config(editorial: EDITORIAL_CONF) do
      get admin_url("/sites/#{@site.id}/pages/creer?kind=editorial")
      assert_select "h2", "Créer un contenu éditorial"
      assert_select "select[name='page[template]'] option[value='framed']", "Visuel encadré"
      assert_select "select[name='page[main_category]'] option[value='travaux']", "Travaux"
      assert_select "input[type='checkbox'][name='page[secondary_categories][]'][value='port-de-plaisance']"
      assert_select "input[name='page[is_home]']", false

      post admin_url("/sites/#{@site.id}/pages"), params: {page: {
        name: "Le port fait peau neuve", kind: "editorial", template: "framed", published_at: "",
        main_category: "port-de-plaisance", secondary_categories: ["", "travaux"], site_id: @site.id
      }}

      page = Sibu::Page.order(:id).last
      assert_redirected_to "/sites/#{@site.id}/pages?tab=editorial"
      assert page.editorial?
      assert_equal "actualites/le-port-fait-peau-neuve", page.path
      assert_equal "framed", page.template
      assert_equal %w[port-de-plaisance travaux], page.categories
      assert_equal :draft, page.publication_status
    end
  end

  test "publishes an editorial content from its settings" do
    with_sibu_config(editorial: EDITORIAL_CONF) do
      page = editorial("Brouillon")

      patch admin_url("/sites/#{@site.id}/pages/#{page.id}"), params: {page: {published_at: "2026-06-03T09:00", kind: "", main_category: "travaux"}}

      page.reload
      assert_equal Time.zone.parse("2026-06-03 09:00"), page.published_at
      assert page.editorial?
      assert_equal %w[travaux], page.categories
    end
  end

  test "edits the site editorial categories" do
    with_sibu_config(editorial: EDITORIAL_CONF) do
      get admin_url("/sites/#{@site.id}/parametrer")
      assert_select "textarea[name='site[editorial_categories_text]']", /Port de plaisance\s+Travaux/

      patch admin_url("/sites/#{@site.id}"), params: {site: {editorial_categories_text: "Aquaparc\nEn images"}}

      assert_equal({"aquaparc" => "Aquaparc", "en-images" => "En images"}, @site.reload.editorial_categories)
    end
  end
end
