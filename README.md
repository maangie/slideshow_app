# slideshow_app
## 目的
キーワード合致する SlideShare を検索します

## 使い方

```
% git clone https://github.com/maangie/slideshow_app.git
% cd slideshow_app
% bin/setup --skip-server
```

[SlideShare » Apply For API Keys](http://www.slideshare.net/developers/applyforapi) から入手した API キーと秘密鍵を、
環境変数 `SLIDESHARE_API_KEY` と `SLIDESHARE_API_SECRET` に設定してから起動します。

```
% SLIDESHARE_API_KEY=... SLIDESHARE_API_SECRET=... bin/rails server
```

API キーが設定されていないときは、検索するとその旨を表示します。

## テスト

```
% bin/rails test
% bin/rails test:system  # Chrome が必要
```

テストでは SlideShare API に問い合わせず、決まった応答を返す偽物を使います。
