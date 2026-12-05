require "test_helper"
require "capybara/selenium/driver"
require "capybara/selenium/driver_specializations/chrome_driver"

# Capybara 3.40.0 はテストの後始末で Storage.clearDataForOrigin に origin: "*" を渡すが、
# 新しい Chrome は "* is not a valid URL" として拒否する。
# その呼び出しだけを Cookie の消去 (Network.clearBrowserCookies) に置き換える。
module CapybaraChromeStorageClearPatch
  private

  # Chrome DevTools Protocol のコマンドを実行する。
  #
  # cmd:: コマンド名
  # params:: コマンドの引数
  # 戻り値:: コマンドの結果
  def execute_cdp(cmd, params = {})
    return super unless cmd == "Storage.clearDataForOrigin" && params[:origin] == "*"

    super("Network.clearBrowserCookies")
  end
end
Capybara::Selenium::Driver::ChromeDriver.prepend(CapybaraChromeStorageClearPatch)

# ブラウザ (ヘッドレス Chrome) を操作して画面の動きを確かめるテストの基底クラス。
class ApplicationSystemTestCase < ActionDispatch::SystemTestCase
  driven_by :selenium, using: :headless_chrome, screen_size: [ 1400, 1400 ]
end
