import { Controller } from "@hotwired/stimulus"

// Header hamburger menu: the button opens and closes the list of nav items.
// Clicking outside the menu or pressing Escape closes it.
export default class extends Controller {
  static targets = ["button", "items"]

  toggle() {
    this.isOpen ? this.close() : this.open()
  }

  open() {
    this.itemsTarget.hidden = false
    this.buttonTarget.setAttribute("aria-expanded", "true")
  }

  close(event) {
    if (!this.isOpen) return
    this.itemsTarget.hidden = true
    this.buttonTarget.setAttribute("aria-expanded", "false")
    // After Escape, put focus back on the button so keyboard users aren't lost.
    if (event?.type === "keydown") this.buttonTarget.focus()
  }

  closeOnClickOutside(event) {
    if (!this.element.contains(event.target)) this.close()
  }

  get isOpen() {
    return !this.itemsTarget.hidden
  }
}
