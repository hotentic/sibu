require "test_helper"

class MediaLibraryTest < ActionDispatch::IntegrationTest
  setup do
    @site = sibu_sites(:site_one)
    @page = sibu_pages(:home_page)
  end

  teardown do
    FileUtils.rm_rf(Rails.public_path.join("uploads"))
    FileUtils.rm_rf(Rails.public_path.join("documents"))
  end

  test "uploads an image and generates its resized versions" do
    assert_difference -> { Sibu::Image.count } => 1 do
      post admin_url("/images"), params: {image: {user_id: 1, alt: "Texte alternatif", file: image_upload}}
    end

    image = Sibu::Image.order(:id).last
    assert_redirected_to "/images"
    assert_equal "Texte alternatif", image.alt
    { large: 1024, medium: 640, small: 320 }.each do |size, max_width|
      url = image.file_url(size)
      assert_match %r{\A/uploads/store/1/resized/sample-#{size}-\w+\.jpg\z}, url
      assert_equal max_width, MiniMagick::Image.open(Rails.public_path.join(url.delete_prefix("/")).to_s).width
    end
  end

  test "keeps svg images untouched" do
    post admin_url("/images"), params: {image: {user_id: 1, file: fixture_file_upload("sample.svg", "image/svg+xml")}}

    image = Sibu::Image.order(:id).last
    assert image.file_url(:medium).end_with?(".svg")
  end

  test "uploads an image directly into a page element" do
    post admin_url("/images"), params: {
      image: {user_id: 1, alt: "Nouveau visuel", file: image_upload},
      page_id: @page.id, entity_type: "page", section_id: "s_title", element_id: "visual", img_id: "visual", size: "medium"
    }

    image = Sibu::Image.order(:id).last
    assert_redirected_to "/sites/#{@site.id}/pages/#{@page.id}/editer"
    element = @page.reload.element("s_title", "visual")
    assert_equal image.file_url(:medium), element["src"]
    assert_equal "Nouveau visuel", element["alt"]
  end

  test "lists, updates and deletes images" do
    post admin_url("/images"), params: {image: {user_id: 1, file: image_upload}}
    image = Sibu::Image.order(:id).last

    get admin_url("/images")
    assert_response :success

    patch admin_url("/images/#{image.id}"), params: {image: {alt: "Modifié", credits: "Photographe"}}
    assert_redirected_to "/images"
    assert_equal "Photographe", image.reload.credits

    assert_difference -> { Sibu::Image.count } => -1 do
      delete admin_url("/images/#{image.id}")
    end
  end

  test "uploads, lists and deletes documents" do
    assert_difference -> { Sibu::Document.count } => 1 do
      post admin_url("/documents"), params: {document: {user_id: 1, file: fixture_file_upload("sample.pdf", "application/pdf")}}
    end

    document = Sibu::Document.order(:id).last
    assert_redirected_to "/documents"
    assert_equal "sample.pdf", document.file_name
    assert File.exist?(Rails.public_path.join(document.file_url.delete_prefix("/")))

    get admin_url("/documents")
    assert_response :success
    assert_match "sample.pdf", response.body

    assert_difference -> { Sibu::Document.count } => -1 do
      delete admin_url("/documents/#{document.id}")
    end
  end

  private

  def image_upload
    fixture_file_upload("sample.jpg", "image/jpeg")
  end
end
