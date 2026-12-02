import { Controller } from "@hotwired/stimulus"

// Inline task edit row: focuses the name field when it appears and cancels
// the edit on Escape.
export default class extends Controller {
  static targets = ["input", "cancel"]

  connect() {
    const input = this.inputTarget
    input.focus()
    // Put the cursor at the end rather than selecting the whole name.
    const end = input.value.length
    input.setSelectionRange(end, end)
  }

  cancel(event) {
    event.preventDefault()
    this.cancelTarget.click()
  }
}
