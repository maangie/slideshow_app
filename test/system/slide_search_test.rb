require "application_system_test_case"

# ブラウザでキーワードを入れて検索し、スライドの一覧が表示されることを確かめるテスト。
# SlideShare API の代わりに FakeSlideshare の応答を使う。
class SlideSearchTest < ApplicationSystemTestCase
  # 複数件見つかったとき、説明付きのリンクが並び、「通信中...」が消えることを確かめる。
  #
  # 戻り値:: なし
  test "検索するとスライドへのリンクが並ぶ" do
    slides = [ { title: "Rails 入門", url: "https://example.com/1", description: "はじめての Rails" },
               { title: "Ruby 入門", url: "https://example.com/2", description: "" } ]

    FakeSlideshare.with_client(FakeSlideshare.client(slides)) do
      visit root_url
      fill_in "keywd", with: "ruby"
      click_on "検索"

      within "#result" do
        assert_link "Rails 入門 (はじめての Rails)", href: "https://example.com/1"
        assert_link "Ruby 入門", href: "https://example.com/2", exact: true
      end
      assert_no_text "通信中..."
      assert_current_path root_path
    end
  end

  # 1 件だけ見つかったとき (応答が配列にならないとき) も表示できることを確かめる。
  #
  # 戻り値:: なし
  test "1 件だけ見つかったときも表示する" do
    slides = [ { title: "Rails 入門", url: "https://example.com/1", description: "" } ]

    FakeSlideshare.with_client(FakeSlideshare.client(slides)) do
      visit root_url
      fill_in "keywd", with: "rails"
      click_on "検索"

      assert_selector "#result li", count: 1
      assert_link "Rails 入門", href: "https://example.com/1"
    end
  end

  # 見つからなかったら、前の結果を消して空にすることを確かめる。
  #
  # 戻り値:: なし
  test "見つからなければ一覧を空にする" do
    visit root_url

    FakeSlideshare.with_client(FakeSlideshare.client([ { title: "Rails 入門", url: "https://example.com/1" } ])) do
      fill_in "keywd", with: "rails"
      click_on "検索"
      assert_selector "#result li", count: 1
    end

    FakeSlideshare.with_client(FakeSlideshare.client([])) do
      fill_in "keywd", with: "no-such-slide"
      click_on "検索"
      assert_no_selector "#result li"
    end
  end

  # API キーが無いときは、その旨を一覧に表示することを確かめる。
  #
  # 戻り値:: なし
  test "API キーが無ければエラーを表示する" do
    FakeSlideshare.with_client(SlideshareClient.new(api_key: nil, api_secret: nil)) do
      visit root_url
      fill_in "keywd", with: "ruby"
      click_on "検索"

      assert_selector "#result li.error", text: "SLIDESHARE_API_KEY"
    end
  end
end
