import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["source", "button"]
  static values = {
    feedbackText: String,
    originalText: String
  }

  connect() {
    this.originalTextValue = this.buttonTarget.innerText
  }

  async copy(event) {
    event.preventDefault()
    
    // Copy to clipboard
    const text = this.sourceTarget.innerText || this.sourceTarget.value
    await navigator.clipboard.writeText(text)

    // Visual feedback
    this.buttonTarget.innerText = this.feedbackTextValue || "Copied!"
    this.buttonTarget.classList.add("text-emerald-600", "border-emerald-600", "bg-emerald-50")
    
    setTimeout(() => {
      this.buttonTarget.innerText = this.originalTextValue
      this.buttonTarget.classList.remove("text-emerald-600", "border-emerald-600", "bg-emerald-50")
    }, 2000)
  }
}
