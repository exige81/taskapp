import { Controller } from "@hotwired/stimulus"

// Shows and hides archived tasks at the bottom of the task list. The first
// show lets the link load them into the frame (see tasks#archived); after
// that the link only toggles the frame.
export default class extends Controller {
  static targets = ["frame", "link"]
  static values = { showLabel: String, hideLabel: String }

  toggle(event) {
    const frame = this.frameTarget
    const showing = frame.hidden

    // Already loaded (or hiding): skip the request and just flip visibility.
    if (!showing || frame.hasAttribute("src")) event.preventDefault()

    frame.hidden = !showing
    this.linkTarget.textContent = showing ? this.hideLabelValue : this.showLabelValue
    this.linkTarget.setAttribute("aria-expanded", showing)
  }
}
