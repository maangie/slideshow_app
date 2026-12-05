require "net/http"

# SlideShare API (search_slideshows) でスライドを検索するクライアント。
# API キーと秘密鍵は環境変数 SLIDESHARE_API_KEY と SLIDESHARE_API_SECRET から読む。
class SlideshareClient
  HOST = "www.slideshare.net".freeze
  SEARCH_PATH = "/api/2/search_slideshows".freeze

  # API キーか秘密鍵が設定されていないときに投げる例外。
  class NotConfigured < StandardError; end

  # API への問い合わせに失敗したときに投げる例外。
  class RequestFailed < StandardError; end

  # 問い合わせ中に起こりうる通信の例外。
  NETWORK_ERRORS = [ SocketError, SystemCallError, Timeout::Error, OpenSSL::SSL::SSLError, Net::HTTPBadResponse ].freeze

  # クライアントを作る。
  #
  # api_key:: SlideShare の API キー
  # api_secret:: SlideShare の秘密鍵
  # fetch:: URI を受け取って Net::HTTPResponse を返す手続き (テストで差し替える)
  # 戻り値:: SlideshareClient
  def initialize(api_key: ENV["SLIDESHARE_API_KEY"], api_secret: ENV["SLIDESHARE_API_SECRET"],
                 fetch: ->(uri) { Net::HTTP.get_response(uri) })
    @api_key = api_key
    @api_secret = api_secret
    @fetch = fetch
  end

  # API キーと秘密鍵が設定されているかどうかを返す。
  #
  # 戻り値:: 設定されていれば true
  def configured?
    @api_key.present? && @api_secret.present?
  end

  # キーワードに合致するスライドを検索し、API の XML を Hash にして返す。
  #
  # keyword:: 検索するキーワード
  # now:: 署名に使う現在時刻
  # 戻り値:: API の応答 (XML) を Hash.from_xml で変換したもの
  def search(keyword, now: Time.now)
    raise NotConfigured, "SLIDESHARE_API_KEY と SLIDESHARE_API_SECRET を設定してください" unless configured?

    response = begin
      @fetch.call(search_uri(keyword, now: now))
    rescue *NETWORK_ERRORS => e
      raise RequestFailed, "SlideShare に接続できませんでした: #{e.message}"
    end
    raise RequestFailed, "SlideShare がエラーを返しました: #{response.code}" unless response.is_a?(Net::HTTPSuccess)

    Hash.from_xml(response.body)
  end

  # 検索に使う URI を組み立てる。署名 (hash) は秘密鍵とタイムスタンプの SHA1。
  #
  # keyword:: 検索するキーワード
  # now:: 署名に使う現在時刻
  # 戻り値:: URI::HTTPS
  def search_uri(keyword, now: Time.now)
    ts = now.to_i
    query = URI.encode_www_form(
      q: keyword, lang: "ja", api_key: @api_key, hash: Digest::SHA1.hexdigest("#{@api_secret}#{ts}"), ts: ts
    )
    URI::HTTPS.build(host: HOST, path: SEARCH_PATH, query: query)
  end
end
