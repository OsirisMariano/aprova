import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["input", "toggle", "showIcon", "hideIcon"]

  connect() {
    // Progressive enhancement: o botão só aparece quando o JS está ativo.
    if (this.hasToggleTarget) this.toggleTarget.hidden = false
  }

  toggle() {
    const revealing = this.inputTarget.type === "password"

    this.inputTarget.type = revealing ? "text" : "password"
    this.toggleTarget.setAttribute("aria-pressed", revealing ? "true" : "false")
    this.toggleTarget.setAttribute("aria-label", revealing ? "Ocultar senha" : "Mostrar senha")

    // SVGElement não herda `hidden` de HTMLElement: usar o atributo.
    if (this.hasShowIconTarget) this.setIcon(this.showIconTarget, !revealing)
    if (this.hasHideIconTarget) this.setIcon(this.hideIconTarget, revealing)
  }

  setIcon(icon, visible) {
    if (visible) icon.removeAttribute("hidden")
    else icon.setAttribute("hidden", "")
  }
}
