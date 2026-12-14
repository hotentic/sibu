require "test_helper"

class SitesAndPagesAdminTest < ActionDispatch::IntegrationTest
  setup do
    @site = sibu_sites(:site_one)
    @page = sibu_pages(:page_one)
  end

  test "lists sites" do
    get admin_url("/sites")

    assert_response :success
    assert_match @site.name, response.body
  end

  test "creates a site initialized from its template" do
    sibu_site_templates(:template_one).update!(pages: [{"name" => "Accueil", "is_home" => "true", "sections" => []}])

    assert_difference -> { Sibu::Site.count } => 1, -> { Sibu::Page.count } => 1 do
      post admin_url("/sites"), params: {site: {name: "Nouveau", site_template_id: @site.site_template_id, version: "fr", domain: "new.site"}}
    end

    assert_redirected_to "/sites"
    assert_equal "", Sibu::Site.order(:id).last.pages.first.path
  end

  test "renders site settings form" do
    get admin_url("/sites/#{@site.id}/parametrer")

    assert_response :success
  end

  test "updates a site" do
    patch admin_url("/sites/#{@site.id}"), params: {site: {name: "Renommé"}}

    assert_redirected_to "/sites"
    assert_equal "Renommé", @site.reload.name
  end

  test "duplicates a site with its pages" do
    assert_difference -> { Sibu::Site.count } => 1, -> { Sibu::Page.count } => @site.pages.count do
      post admin_url("/sites/#{@site.id}/duplicate")
    end
  end

  test "lists site pages" do
    get admin_url("/sites/#{@site.id}/pages")

    assert_response :success
    assert_match @page.name, response.body
  end

  test "renders new page form" do
    get admin_url("/sites/#{@site.id}/pages/creer")

    assert_response :success
  end

  test "creates a page with a path derived from its name" do
    assert_difference -> { Sibu::Page.count } => 1 do
      post admin_url("/sites/#{@site.id}/pages"), params: {page: {name: "Nouvelle Page", site_id: @site.id, title: "Titre"}}
    end

    assert_redirected_to "/sites/#{@site.id}/pages"
    assert_equal "nouvelle-page", Sibu::Page.order(:id).last.path
  end

  test "shows the page form again when the page is invalid" do
    assert_no_difference -> { Sibu::Page.count } do
      post admin_url("/sites/#{@site.id}/pages"), params: {page: {name: "", site_id: @site.id}}
    end

    assert_response :unprocessable_entity
    assert_select "form[action='/sites/#{@site.id}/pages']"
  end

  test "lists the creation actions apart from the page tabs" do
    get admin_url("/sites/#{@site.id}/pages")

    assert_select ".sibu_toolbar .sibu_tabs"
    assert_select ".sibu_toolbar .sibu_buttons a.sibu_button", "Créer une page"
  end

  test "renders page settings form" do
    get admin_url("/sites/#{@site.id}/pages/#{@page.id}/parametrer")

    assert_response :success
    assert_select ".sibu_checkboxes label input[type=checkbox][name='page[is_home]']"
  end

  test "updates page metadata" do
    patch admin_url("/sites/#{@site.id}/pages/#{@page.id}"), params: {page: {title: "Nouveau titre", description: "Desc"}}

    assert_redirected_to "/sites/#{@site.id}/pages"
    assert_equal "Nouveau titre", @page.reload.title
    assert_equal "Desc", @page.description
  end

  test "duplicates a page" do
    assert_difference -> { Sibu::Page.count } => 1 do
      post admin_url("/sites/#{@site.id}/pages/#{@page.id}/duplicate")
    end
  end

  test "deletes a page" do
    assert_difference -> { Sibu::Page.count } => -1 do
      delete admin_url("/sites/#{@site.id}/pages/#{@page.id}")
    end
  end
end
