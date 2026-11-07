import { Controller } from "@hotwired/stimulus"

const IDLE = "idle"
const PROMOTER = "promoter"
const DETRACTOR = "detractor"

export default class extends Controller {
  static targets = ["error", "hint"]

  connect() {
    this.applyState(this.selectedRating())
  }

  select(event) {
    this.applyState(Number(event.target.value))
    this.hideError()
  }

  validate(event) {
    if (this.selectedRating()) return

    event.preventDefault()
    this.showError()

    const firstStar = this.element.querySelector("input[name='rating']")
    if (firstStar) firstStar.focus()
  }

  applyState(rating) {
    const state = this.stateFor(rating)
    this.element.dataset.ratingState = state
    this.updateHint(state)
  }

  updateHint(state) {
    if (!this.hasHintTarget) return

    const copy = this.hintTarget.dataset[`${state}Copy`]
    if (copy) this.hintTarget.textContent = copy
  }

  selectedRating() {
    const checked = this.element.querySelector("input[name='rating']:checked")
    return checked ? Number(checked.value) : 0
  }

  stateFor(rating) {
    if (!rating) return IDLE
    return rating >= 4 ? PROMOTER : DETRACTOR
  }

  showError() {
    if (this.hasErrorTarget) this.errorTarget.hidden = false
  }

  hideError() {
    if (this.hasErrorTarget) this.errorTarget.hidden = true
  }
}
