require "test_helper"

# AjaxController のテスト。
class AjaxControllerTest < ActionDispatch::IntegrationTest
  # キーワードの入力欄と、Stimulus の設定が表示されることを確かめる。
  #
  # 戻り値:: なし
  test "キーワードの入力欄を表示する" do
    get root_url

    assert_response :success
    assert_select "[data-controller=slide-search]" do
      assert_select "form#slide_search[action=?][data-action=?]", ajax_search_slide_path,
                    "submit->slide-search#search"
      assert_select "input[name=keywd]"
      assert_select "#progress[data-slide-search-target=progress]"
      assert_select "ul#result[data-slide-search-target=result]"
    end
  end

  # 検索すると、API の応答を JSON にして返すことを確かめる。
  #
  # 戻り値:: なし
  test "検索すると API の応答を JSON で返す" do
    client = FakeSlideshare.client([ { title: "Rails 入門", url: "https://example.com/1", description: "説明" },
                                     { title: "Ruby 入門", url: "https://example.com/2", description: "" } ])

    FakeSlideshare.with_client(client) do
      post ajax_search_slide_url, params: { keywd: "ruby" }, as: :json
    end

    assert_response :success
    slideshows = response.parsed_body["Slideshows"]
    assert_equal "2", slideshows.dig("Meta", "NumResults")
    assert_equal [ "Rails 入門", "Ruby 入門" ], slideshows["Slideshow"].pluck("Title")
  end

  # API キーが無ければ 503 を返すことを確かめる。
  #
  # 戻り値:: なし
  test "API キーが無ければ 503 を返す" do
    FakeSlideshare.with_client(SlideshareClient.new(api_key: nil, api_secret: nil)) do
      post ajax_search_slide_url, params: { keywd: "ruby" }, as: :json
    end

    assert_response :service_unavailable
    assert_match "SLIDESHARE_API_KEY", response.parsed_body["error"]
  end

  # API への問い合わせに失敗したら 502 を返すことを確かめる。
  #
  # 戻り値:: なし
  test "API への問い合わせに失敗したら 502 を返す" do
    client = SlideshareClient.new(api_key: "key", api_secret: "secret",
                                  fetch: ->(_uri) { raise Errno::ECONNREFUSED })

    FakeSlideshare.with_client(client) do
      post ajax_search_slide_url, params: { keywd: "ruby" }, as: :json
    end

    assert_response :bad_gateway
    assert_match "SlideShare に接続できませんでした", response.parsed_body["error"]
  end
end
