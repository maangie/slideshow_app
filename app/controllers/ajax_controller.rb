# キーワードで SlideShare を検索する画面と、その検索結果を JSON で返す API のコントローラ。
# 画面側では slide-search (Stimulus) が JSON を受け取って一覧を組み立てる。
class AjaxController < ApplicationController
  # SlideshareClient を作る手続き。テストで偽物に差し替える。
  class_attribute :slideshare_client_factory, default: -> { SlideshareClient.new }

  # GET / または GET /ajax/keywd
  # キーワードの入力欄を表示する。
  #
  # 戻り値:: なし
  def keywd
  end

  # POST /ajax/search_slide
  # キーワードで SlideShare を検索し、API の応答を JSON にして返す。
  # API キーが無ければ 503、問い合わせに失敗したら 502 を返す。
  #
  # 戻り値:: なし
  def search_slide
    render json: slideshare_client_factory.call.search(params[:keywd].to_s)
  rescue SlideshareClient::NotConfigured => e
    render json: { error: e.message }, status: :service_unavailable
  rescue SlideshareClient::RequestFailed => e
    render json: { error: e.message }, status: :bad_gateway
  end
end
