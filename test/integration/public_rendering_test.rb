require "test_helper"

class PublicRenderingTest < ActionDispatch::IntegrationTest
  setup do
    @home = sibu_pages(:home_page)
  end

  test "renders page sections content from the sibu DSL" do
    get published_url("/")

    assert_response :success
    assert_select "title", "Home page"
    assert_select "section.title_section h1 span#title", "Bienvenue"
    assert_select "section.title_section div.intro p strong", "Intro"
    assert_select "section.title_section img[src='/uploads/store/hero.jpg'][alt='Visuel principal'][loading='lazy']"
    assert_select "section.paragraph_section h2", "Un titre"
    assert_select "section.paragraph_section iframe[src='https://example.org/embed']"
  end

  test "makes the host application custom helper available to site templates" do
    get published_url("/")

    assert_select "#host_signature", "Signature du site hôte"
  end

  test "renders repeated links with nested elements" do
    get published_url("/")

    assert_select "section.list_section_one a.card_link", 2
    assert_select "section.list_section_one a.card_link[href='/activites'] h4", "Activités"
    assert_select "section.list_section_one a.card_link[href='/activites'] img[src='/uploads/store/a.jpg']"
    assert_select "section.list_section_one a.card_link[href='/segment1/segment2'] h4", "Page un"
  end

  test "renders repeated groups with nested elements" do
    get published_url("/")

    assert_select "section.list_section_two details.question", 2
    assert_select "section.list_section_two details.question h3", "Première question ?"
    assert_select "section.list_section_two details.question div p", "Deuxième réponse"
  end

  test "renders site sections with internal and external links" do
    get published_url("/")

    assert_select "header#header nav a[href='/segment1']", "Page deux"
    assert_select "header#header nav a[href='https://example.org'][target='_blank']", "Externe"
    assert_select "footer#footer h3", "Pied de page"
  end

  test "renders the default content declared by the template for missing elements" do
    get published_url("/")

    assert_select "footer#footer h3", "Pied de page"
    assert_select "footer#footer div#footer_about p", "À propos par défaut"
    assert_select "footer#footer a.contact_link[href='/contact']", "Nous contacter"
    assert_select "footer#footer [default]", 0
  end

  test "does not expose edition attributes on published pages" do
    get published_url("/")

    assert_select "[data-sb-id]", 0
    assert_select "[data-id]", 0
    assert_select "[data-type]", 0
  end

  test "renders default content for missing elements" do
    get published_url("/segment1")

    assert_response :success
    assert_select "section.title_section h1 span#title", Sibu::DEFAULT_TEXT
    assert_select "section.title_section div.intro p", Sibu::DEFAULT_PARAGRAPH
    assert_select "section.title_section img[src='#{Sibu::DEFAULT_IMG}']"
  end

  test "renders document metadata for published pages" do
    get published_url("/")

    assert_select "html[lang='fr']"
    assert_select "meta[name='description'][content='Description de la home']"
    assert_select "link[rel='canonical'][href='http://www.published.site/']"
    assert_select "title", "Home page"
    assert_select "meta[property='og:title'][content='Home page']"
  end

  test "renders csrf data and starts a session on published pages by default" do
    with_forgery_protection do
      get published_url("/")
    end

    assert_select "meta[name='csrf-token']", 1
    assert_match "_dummy_session", response.headers["Set-Cookie"].to_s
  end

  test "keeps published pages free of session and csrf data when public session is disabled" do
    with_forgery_protection do
      with_sibu_config(public_session: false) do
        get published_url("/")
      end
    end

    assert_select "meta[name='csrf-token']", 0
    assert_nil response.headers["Set-Cookie"]
  end

  test "does not set cache headers by default" do
    get published_url("/")

    assert_no_match "max-age=300", response.headers["Cache-Control"].to_s
    assert_no_match "public", response.headers["Cache-Control"].to_s
  end

  test "sets private cache headers when http cache is configured with a public session" do
    with_sibu_config(http_cache: 5.minutes) do
      get published_url("/")
    end

    assert_match "max-age=300", response.headers["Cache-Control"]
    assert_match "private", response.headers["Cache-Control"]
    assert_no_match "public", response.headers["Cache-Control"]
  end

  test "sets public cache headers when http cache is configured without public session" do
    with_sibu_config(http_cache: 5.minutes, public_session: false) do
      get published_url("/")
    end

    assert_match "max-age=300", response.headers["Cache-Control"]
    assert_match "public", response.headers["Cache-Control"]
    assert_nil response.headers["Set-Cookie"]
  end

  test "exposes site custom styles as css properties when enabled" do
    sibu_sites(:site_one).update!(primary_color: "#AABB15", primary_font: "Barlow")

    with_sibu_config(custom_styles: true) do
      get published_url("/")
    end

    assert_match "--sibu-primary-color: #AABB15;", response.body
    assert_match "--sibu-primary-font: Barlow;", response.body
  end

  test "renders the not found template with a 404 status" do
    get published_url("/unknown/page")

    assert_response :not_found
    assert_match "Not found", response.body
  end
end
