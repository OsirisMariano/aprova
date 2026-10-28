import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["ratingInput", "promoterBox", "detractorBox", "starButton", "form"]

  select(event) {
    const rating = parseInt(event.currentTarget.dataset.star, 10)
    if (!rating) return

    if (this.hasRatingInputTarget) {
      this.ratingInputTarget.value = rating
    }

    this.starButtonTargets.forEach((btn) => {
      const btnStar = parseInt(btn.dataset.star, 10)
      const svg = btn.querySelector("svg")
      if (btnStar <= rating) {
        svg.classList.remove("text-slate-300")
        svg.classList.add("text-amber-400")
      } else {
        svg.classList.remove("text-amber-400")
        svg.classList.add("text-slate-300")
      }
    })

    if (rating >= 4) {
      if (this.hasPromoterBoxTarget) this.promoterBoxTarget.classList.remove("hidden")
      if (this.hasDetractorBoxTarget) this.detractorBoxTarget.classList.add("hidden")
    } else {
      if (this.hasPromoterBoxTarget) this.promoterBoxTarget.classList.add("hidden")
      if (this.hasDetractorBoxTarget) this.detractorBoxTarget.classList.remove("hidden")
    }
  }
}
