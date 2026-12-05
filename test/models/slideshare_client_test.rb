require "test_helper"

# SlideshareClient のテスト。
class SlideshareClientTest < ActiveSupport::TestCase
  # 検索の URI に、キーワード・API キー・タイムスタンプと、秘密鍵による署名が入ることを確かめる。
  #
  # 戻り値:: なし
  test "検索の URI に署名を付ける" do
    client = SlideshareClient.new(api_key: "my-key", api_secret: "my-secret")
    now = Time.at(1_700_000_000)

    uri = client.search_uri("ruby on rails", now: now)

    assert_equal "https", uri.scheme
    assert_equal "www.slideshare.net", uri.host
    assert_equal "/api/2/search_slideshows", uri.path
    assert_equal(
      { "q" => "ruby on rails", "lang" => "ja", "api_key" => "my-key",
        "hash" => Digest::SHA1.hexdigest("my-secret1700000000"), "ts" => "1700000000" },
      URI.decode_www_form(uri.query).to_h
    )
  end

  # API の XML を Hash にして返すことを確かめる。
  #
  # 戻り値:: なし
  test "検索結果の XML を Hash にして返す" do
    requested = nil
    xml = FakeSlideshare.search_xml([ { title: "Rails 入門", url: "https://example.com/1", description: "説明" } ])
    client = SlideshareClient.new(api_key: "key", api_secret: "secret",
                                  fetch: ->(uri) { requested = uri; FakeSlideshare.response(xml) })

    result = client.search("rails")

    assert_equal "rails", URI.decode_www_form(requested.query).to_h["q"]
    assert_equal "1", result.dig("Slideshows", "Meta", "NumResults")
    assert_equal "Rails 入門", result.dig("Slideshows", "Slideshow", "Title")
  end

  # API キーか秘密鍵が無ければ、問い合わせずに NotConfigured を投げることを確かめる。
  #
  # 戻り値:: なし
  test "API キーが無ければ NotConfigured を投げる" do
    client = SlideshareClient.new(api_key: "", api_secret: "secret", fetch: ->(_uri) { flunk "問い合わせてはいけない" })

    assert_not client.configured?
    assert_raises(SlideshareClient::NotConfigured) { client.search("rails") }
  end

  # API がエラーを返したり接続できなかったりしたら RequestFailed を投げることを確かめる。
  #
  # 戻り値:: なし
  test "API のエラーや接続の失敗では RequestFailed を投げる" do
    error_response = FakeSlideshare.response("Not Acceptable", code: "406")
    [ ->(_uri) { error_response }, ->(_uri) { raise SocketError, "getaddrinfo failed" } ].each do |fetch|
      client = SlideshareClient.new(api_key: "key", api_secret: "secret", fetch: fetch)

      assert_raises(SlideshareClient::RequestFailed) { client.search("rails") }
    end
  end
end
