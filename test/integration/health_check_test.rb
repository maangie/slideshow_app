require "test_helper"

# アプリケーションが例外なく起動し、ヘルスチェックに応答することを確かめるテスト。
class HealthCheckTest < ActionDispatch::IntegrationTest
  # /up が 200 を返すことを確かめる。
  #
  # 戻り値:: なし
  test "ヘルスチェックが 200 を返す" do
    get rails_health_check_path

    assert_response :success
  end
end
