import { Controller } from "@hotwired/stimulus"

/**
 * キーワードで SlideShare を検索し、見つかったスライドの一覧を表示するコントローラ。
 * 元は jQuery の ajax:success で書いていたものを Stimulus と fetch で書き直している。
 */
export default class extends Controller {
  static targets = ["progress", "result"]

  /**
   * フォームの送信を止めて fetch で送り、結果の一覧を表示する。通信中はその旨を表示する。
   * @param {SubmitEvent} event フォームの送信イベント
   * @returns {Promise<void>} 一覧を表示し終えたら解決する
   */
  search = async (event) => {
    event.preventDefault()
    const form = event.target
    this.progressTarget.textContent = "通信中..."
    try {
      const response = await fetch(form.action, {
        method: "POST",
        headers: this.requestHeaders(),
        body: new FormData(form),
      })
      const data = await response.json()
      if (!response.ok) {
        this.resultTarget.replaceChildren(this.messageItem(data.error))
        return
      }
      this.resultTarget.replaceChildren(...this.slideshows(data).map(this.slideItem))
    } finally {
      this.progressTarget.textContent = ""
    }
  }

  /**
   * JSON を求めるリクエストヘッダを組み立てる。CSRF トークンがあれば付ける。
   * @returns {Object<string, string>} リクエストヘッダ
   */
  requestHeaders = () => {
    const headers = { Accept: "application/json" }
    const token = document.querySelector('meta[name="csrf-token"]')?.content
    if (token) headers["X-CSRF-Token"] = token
    return headers
  }

  /**
   * API の応答からスライドの配列を取り出す。
   * XML を変換した応答では、1 件のときだけ配列ではなく 1 つのオブジェクトになる。
   * @param {Object} data API の応答
   * @returns {Array<Object>} スライドの配列
   */
  slideshows = (data) => {
    const slideshows = data.Slideshows
    switch (parseInt(slideshows.Meta.NumResults, 10)) {
      case 0: return []
      case 1: return [slideshows.Slideshow]
      default: return slideshows.Slideshow
    }
  }

  /**
   * スライド 1 件分の一覧の項目 (スライドへのリンク) を作る。説明があれば括弧で添える。
   * @param {{URL: string, Title: string, Description: ?string}} slideshow スライド
   * @returns {HTMLLIElement} 一覧の項目
   */
  slideItem = (slideshow) => {
    const link = document.createElement("a")
    link.href = slideshow.URL
    link.textContent = slideshow.Description ? `${slideshow.Title} (${slideshow.Description})` : slideshow.Title

    const item = document.createElement("li")
    item.append(link)
    return item
  }

  /**
   * エラーなどのメッセージを表示する一覧の項目を作る。
   * @param {string} message メッセージ
   * @returns {HTMLLIElement} 一覧の項目
   */
  messageItem = (message) => {
    const item = document.createElement("li")
    item.className = "error"
    item.textContent = message
    return item
  }
}
