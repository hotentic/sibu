require "test_helper"

module Sibu
  class ApplicationHelperTest < ActionView::TestCase
    include Sibu::ApplicationHelper

    test "includes template assets available in the asset load path" do
      assert_match %r{<script src="[^"]*/test[^"]*\.js"}, optional_javascript_include_tag("test")
      assert_match %r{<link rel="stylesheet" href="[^"]*/test[^"]*\.css"}, optional_stylesheet_link_tag("test")
    end

    test "skips template assets missing from the asset load path" do
      assert_nil optional_javascript_include_tag("missing")
      assert_nil optional_stylesheet_link_tag("missing", media: "all")
    end
  end
end
