import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  stop(event) {
    event.preventDefault()
    event.stopPropagation()
  }
}