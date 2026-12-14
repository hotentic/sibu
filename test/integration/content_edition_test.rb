require "test_helper"

class ContentEditionTest < ActionDispatch::IntegrationTest
  setup do
    @site = sibu_sites(:site_one)
    @page = sibu_pages(:home_page)
  end

  test "renders the edition view with edition attributes" do
    get admin_url("/sites/#{@site.id}/pages/#{@page.id}/editer")

    assert_response :success
    assert_select "body.sibu_edit_content"
    assert_select "section[data-sb-id='s_title'][data-sb-entity='page']"
    assert_select "header[data-sb-id='header'][data-sb-entity='site']"
    assert_select "[data-id='title'][data-type='text']"
    assert_select "[data-id='intro'][data-type='paragraph']"
    assert_select "img[data-id='visual'][data-type='media'][data-size='medium']"
    assert_select "a[data-id='links|l1'][data-type='link'][data-repeat='true']"
    assert_select "header a[href='/sites/#{@site.id}/pages/#{sibu_pages(:page_two).id}/editer']", "Page deux"
  end

  test "exposes the template default content of site elements to the edition panel" do
    get admin_url("/sites/#{@site.id}/pages/#{@page.id}/editer")

    assert_select "footer [data-id='footer_about'][data-default=?]", {"text" => "À propos par défaut"}.to_json
    assert_select "footer a[data-id='footer_contact'][data-default=?]", {"text" => "Nous contacter", "value" => "/contact"}.to_json
  end

  test "prefills the edition panel with the template default content of a missing element" do
    get admin_url("/sites/#{@site.id}/pages/#{@page.id}/edit_element.js"),
        params: {section_id: "footer", element_id: "footer_contact", entity: "site", content_type: "link",
                 defaults: {"text" => "Nous contacter", "value" => "/contact", "class" => "valeur-ignoree"}.to_json},
        xhr: true

    assert_response :success
    assert_match "Nous contacter", response.body
    assert_no_match "valeur-ignoree", response.body
  end

  test "renders the published view of a page from the admin host" do
    get admin_url("/sites/#{@site.id}/pages/#{@page.id}")

    assert_response :success
    assert_select "section.title_section h1 span", "Bienvenue"
  end

  %w[text paragraph media link group embed].each do |content_type|
    test "opens the #{content_type} edition panel" do
      get admin_url("/sites/#{@site.id}/pages/#{@page.id}/edit_element.js"),
          params: {section_id: "s_title", element_id: "title", entity: "page", content_type: content_type},
          xhr: true

      assert_response :success
      assert_match "editPanel.innerHTML", response.body
      assert_no_match "error_panel", response.body
    end
  end

  %w[text paragraph media link group embed].each do |content_type|
    test "lets the #{content_type} edition panel be cancelled" do
      get admin_url("/sites/#{@site.id}/pages/#{@page.id}/edit_element.js"),
          params: {section_id: "s_title", element_id: "title", entity: "page", content_type: content_type},
          xhr: true

      assert_match "cancelEdit()", response.body
    end
  end

  test "updates a page element" do
    patch admin_url("/sites/#{@site.id}/pages/#{@page.id}/update_element.js"),
          params: {section_id: "s_title", element_id: "title", entity: "page", element: {id: "title", text: "Nouveau titre"}},
          xhr: true

    assert_response :success
    assert_equal "Nouveau titre", @page.reload.element("s_title", "title")["text"]
  end

  test "updates a nested page element" do
    patch admin_url("/sites/#{@site.id}/pages/#{@page.id}/update_element.js"),
          params: {section_id: "s_faq", element_id: "questions|q1|question", entity: "page",
                   element: {id: "question", text: "Question modifiée ?"}},
          xhr: true

    assert_response :success
    assert_equal "Question modifiée ?", @page.reload.element("s_faq", "questions", "q1", "question")["text"]
  end

  test "keeps nested elements when updating their parent element" do
    patch admin_url("/sites/#{@site.id}/pages/#{@page.id}/update_element.js"),
          params: {section_id: "s_links", element_id: "links|l1", entity: "page", element: {id: "l1", value: "/autre-page"}},
          xhr: true

    assert_response :success
    link = @page.reload.element("s_links", "links", "l1")
    assert_equal "/autre-page", link["value"]
    assert_equal %w[l1img l1title], link["elements"].map { |e| e["id"] }
  end

  test "updates a site element" do
    patch admin_url("/sites/#{@site.id}/pages/#{@page.id}/update_element.js"),
          params: {section_id: "footer", element_id: "footer_title", entity: "site", element: {id: "footer_title", text: "Nouveau pied"}},
          xhr: true

    assert_response :success
    assert_equal "Nouveau pied", @site.reload.element("footer", "footer_title")["text"]
  end

  test "clones a repeated element" do
    post admin_url("/sites/#{@site.id}/pages/#{@page.id}/clone_element.js"),
         params: {section_id: "s_links", element_id: "links|l1", entity: "page"},
         xhr: true

    assert_response :success
    links = @page.reload.elements("s_links", "links")
    assert_equal 3, links.length
    assert_equal links[0]["elements"], links[1]["elements"]
  end

  test "deletes a repeated element" do
    delete admin_url("/sites/#{@site.id}/pages/#{@page.id}/delete_element.js"),
           params: {section_id: "s_links", element_id: "links|l2", entity: "page"},
           xhr: true

    assert_response :success
    assert_equal ["l1"], @page.reload.elements("s_links", "links").map { |l| l["id"] }
  end

  test "adds a child element" do
    post admin_url("/sites/#{@site.id}/pages/#{@page.id}/child_element.js"),
         params: {section_id: "header", element_id: "top_nav|nav1", entity: "site"},
         xhr: true

    assert_response :success
    assert_equal 1, @site.reload.element("header", "top_nav", "nav1")["elements"].length
  end

  test "lists available sections templates" do
    get admin_url("/sites/#{@site.id}/pages/#{@page.id}/new_section.js"),
        params: {section_id: "s_title", entity: "page", after: "true"},
        xhr: true

    assert_response :success
    assert_match "sibu_template_title_section", response.body
    assert_match "sibu_template_list_section_two", response.body
  end

  test "creates a section after an existing one" do
    post admin_url("/sites/#{@site.id}/pages/#{@page.id}/create_section"),
         params: {section_id: "s_title", entity: "page", after: "true",
                  section: {category: "texts", template: "paragraph_section"}}

    assert_redirected_to "/sites/#{@site.id}/pages/#{@page.id}/editer"
    sections = @page.reload.sections
    assert_equal 5, sections.length
    assert_equal "paragraph_section", sections[1]["template"]
  end

  test "deletes a section" do
    delete admin_url("/sites/#{@site.id}/pages/#{@page.id}/delete_section.js"),
           params: {section_id: "s_par", entity: "page"},
           xhr: true

    assert_response :success
    assert_equal %w[s_title s_links s_faq], @page.reload.sections.map { |s| s["id"] }
  end

  test "rejects edition of an unknown section" do
    patch admin_url("/sites/#{@site.id}/pages/#{@page.id}/update_element.js"),
          params: {section_id: "unknown", element_id: "title", entity: "page", element: {id: "title", text: "x"}},
          xhr: true

    assert_redirected_to "/sites"
    assert_equal "Bienvenue", @page.reload.element("s_title", "title")["text"]
  end
end
