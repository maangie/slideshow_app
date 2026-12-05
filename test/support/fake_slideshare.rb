# SlideShare API の代わりに決まった応答を返す、テスト用の部品。
module FakeSlideshare
  # search_slideshows の応答 (XML) を組み立てる。
  #
  # slides:: { title:, url:, description: } の配列
  # 戻り値:: XML の文字列
  def self.search_xml(slides)
    items = slides.map do |slide|
      "<Slideshow><Title>#{slide[:title]}</Title><URL>#{slide[:url]}</URL>" \
        "<Description>#{slide[:description]}</Description></Slideshow>"
    end
    "<?xml version=\"1.0\" encoding=\"UTF-8\"?><Slideshows>" \
      "<Meta><Query>q</Query><NumResults>#{slides.size}</NumResults></Meta>#{items.join}</Slideshows>"
  end

  # 本文を持つ Net::HTTP の応答を作る。
  #
  # body:: 応答の本文
  # code:: ステータスコード
  # 戻り値:: Net::HTTPResponse (ステータスコードに応じた Net::HTTPOK などのサブクラス)
  def self.response(body, code: "200")
    response = Net::HTTPResponse::CODE_TO_OBJ.fetch(code).new("1.1", code, "")
    response.instance_variable_set(:@read, true)
    response.body = body
    response
  end

  # 決まった応答を返す SlideshareClient を作る。
  #
  # slides:: 応答に含めるスライド
  # 戻り値:: SlideshareClient
  def self.client(slides)
    SlideshareClient.new(api_key: "key", api_secret: "secret", fetch: ->(_uri) { response(search_xml(slides)) })
  end

  # ブロックの間だけ、AjaxController が使う SlideshareClient を差し替える。
  #
  # client:: 代わりに使うクライアント
  # 戻り値:: ブロックの戻り値
  def self.with_client(client)
    original = AjaxController.slideshare_client_factory
    AjaxController.slideshare_client_factory = -> { client }
    yield
  ensure
    AjaxController.slideshare_client_factory = original
  end
end
