import { Controller } from "@hotwired/stimulus"

/* global bootstrap */

export default class extends Controller {
  static values = { userId: String }

  connect() {
    this.initAccordion("recentCallsBody")
    this.initAccordion("noAnswerBody")
    this.initOnboarding()
  }

  initAccordion(id) {
    const collapseEl = document.getElementById(id)
    if (!collapseEl) return

    const updateLabel = () => {
      const btn = document.querySelector(`[data-bs-target='#${id}']`)
      if (!btn) return
      const isOpen = collapseEl.classList.contains("show")
      btn.querySelector(".dash-acc-toggle-hide").style.display = isOpen ? "" : "none"
      btn.querySelector(".dash-acc-toggle-show").style.display = isOpen ? "none" : ""
    }

    collapseEl.addEventListener("shown.bs.collapse", updateLabel)
    collapseEl.addEventListener("hidden.bs.collapse", updateLabel)
    updateLabel()
  }

  stopPropagation(event) {
    event.stopPropagation()
  }

  initOnboarding() {
    const storageKey = `takecare_onboarding_seen_${this.userIdValue}`
    if (localStorage.getItem(storageKey)) return

    const el = document.getElementById("onboardingModal")
    if (!el || el.dataset.initialized) return
    el.dataset.initialized = "true"

    const modal = new bootstrap.Modal(el)
    modal.show()

    const dismiss = () => {
      if (document.getElementById("onboardingDismissCheck").checked) {
        localStorage.setItem(storageKey, "1")
      }
      modal.hide()
    }

    document.getElementById("onboardingCloseBtn").addEventListener("click", dismiss)
    document.getElementById("onboardingCloseX").addEventListener("click", dismiss)

    const uploadBtn = el.querySelector("[data-bs-target='#uploadCsvModal']")
    if (uploadBtn) {
      uploadBtn.addEventListener("click", () => {
        if (document.getElementById("onboardingDismissCheck").checked) {
          localStorage.setItem(storageKey, "1")
        }
      })
    }
  }

}
