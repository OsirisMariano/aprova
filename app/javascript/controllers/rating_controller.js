import { Controller } from "@hotwired/stimulus"

const IDLE = "idle"
const PROMOTER = "promoter"
const DETRACTOR = "detractor"

export default class extends Controller {
  static targets = ["error"]

  connect() {
    this.syncState()
  }

  select(event) {
    this.element.dataset.ratingState = this.stateFor(Number(event.target.value))
    this.hideError()
  }

  validate(event) {
    if (this.selectedRating()) return

    event.preventDefault()
    this.showError()

    const firstStar = this.element.querySelector("input[name='rating']")
    if (firstStar) firstStar.focus()
  }

  selectedRating() {
    const checked = this.element.querySelector("input[name='rating']:checked")
    return checked ? Number(checked.value) : 0
  }

  stateFor(rating) {
    if (!rating) return IDLE
    return rating >= 4 ? PROMOTER : DETRACTOR
  }

  syncState() {
    this.element.dataset.ratingState = this.stateFor(this.selectedRating())
  }

  showError() {
    if (this.hasErrorTarget) this.errorTarget.hidden = false
  }

  hideError() {
    if (this.hasErrorTarget) this.errorTarget.hidden = true
  }
}
