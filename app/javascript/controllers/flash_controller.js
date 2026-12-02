import { Controller } from "@hotwired/stimulus"

// Fades out a flash message after a few seconds, or immediately on click.
export default class extends Controller {
  static values = { timeout: { type: Number, default: 4000 } }

  connect() {
    this.timer = setTimeout(() => this.dismiss(), this.timeoutValue)
  }

  disconnect() {
    clearTimeout(this.timer)
  }

  dismiss() {
    clearTimeout(this.timer)
    this.element.classList.add("dismissed")
    setTimeout(() => this.element.remove(), 300)
  }
}
