import { Controller } from "@hotwired/stimulus"

// Inline task edit row: focuses the name field when it appears, keeps the
// cell sized to fit what's typed, and cancels the edit on Escape.
export default class extends Controller {
  static targets = ["input", "sizer", "cancel"]

  connect() {
    // The sizer starts with the saved name; the cell never shrinks below it
    // while editing, so clearing the field doesn't collapse the column.
    this.originalName = this.sizerTarget.textContent
    this.resize()

    const input = this.inputTarget
    input.focus()
    // Put the cursor at the end rather than selecting the whole name.
    const end = input.value.length
    input.setSelectionRange(end, end)
  }

  resize() {
    const value = this.inputTarget.value
    this.sizerTarget.textContent = value.length > this.originalName.length ? value : this.originalName
  }

  cancel(event) {
    event.preventDefault()
    this.cancelTarget.click()
  }
}
