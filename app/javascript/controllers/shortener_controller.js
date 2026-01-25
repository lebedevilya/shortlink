import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["encodeResult", "decodeResult"]

  async encode(event) {
    event.preventDefault()
    const formData = new FormData(event.target)
    const url = formData.get("url")
    const expiresInDays = formData.get("expires_in_days")
    await this.submit("/encode", { url, expires_in_days: expiresInDays }, this.encodeResultTarget)
  }

  async decode(event) {
    event.preventDefault()
    const formData = new FormData(event.target)
    const shortUrl = formData.get("short_url")
    await this.submit("/decode", { short_url: shortUrl }, this.decodeResultTarget)
  }

  async submit(endpoint, payload, target) {
    this.renderLoading(target)

    try {
      const response = await fetch(endpoint, {
        method: "POST",
        headers: {
          "Accept": "application/json",
          "Content-Type": "application/json"
        },
        body: JSON.stringify(payload)
      })

      const data = await response.json()

      if (!response.ok) {
        this.renderError(target, data.error || "Something went wrong.")
        return
      }

      this.renderSuccess(target, data)
    } catch (error) {
      this.renderError(target, "Network error. Try again.")
    }
  }

  renderLoading(target) {
    target.innerHTML = "<span class=\"text-sm font-semibold text-slate-500\">Working...</span>"
  }

  renderSuccess(target, data) {
    const expiresAt = data.expires_at ? new Date(data.expires_at).toLocaleDateString() : "Never"
    target.innerHTML = `
      <p class="text-xs font-semibold uppercase tracking-[0.3em] text-slate-500">Result</p>
      <a class="mt-2 block max-w-full break-words whitespace-normal text-base font-semibold text-slate-900" href="${data.short_url}" target="_blank" rel="noopener">${data.short_url}</a>
      <p class="mt-2 text-xs text-slate-500">Expires: ${expiresAt}</p>
      <span class="text-xs text-slate-600">${data.url}</span>
    `
  }

  renderError(target, message) {
    target.innerHTML = `<span class="text-sm font-semibold text-rose-600">${message}</span>`
  }
}
