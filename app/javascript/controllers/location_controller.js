// app/javascript/controllers/location_controller.js
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["status"]

  connect() {
    if (this.isDriver) {
      this.startLocationTracking()
    } else {
      this.startLocationUpdates()
    }
  }

  startLocationTracking() {
    this.trackingInterval = setInterval(() => {
      if (navigator.geolocation) {
        navigator.geolocation.getCurrentPosition(position => {
          const latitude = position.coords.latitude
          const longitude = position.coords.longitude

          this.sendLocationUpdate(latitude, longitude)
        })
      }
    }, 10000) // A cada 10 segundos
  }

  sendLocationUpdate(latitude, longitude) {
    fetch(this.updateUrl, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'X-CSRF-Token': this.csrfToken
      },
      body: JSON.stringify({
        latitude: latitude,
        longitude: longitude,
        route_id: this.routeId
      })
    })
    .then(response => response.json())
    .then(data => {
      if (data.success) {
        if (this.hasStatusTarget) {
          this.statusTarget.textContent = 'Localização atualizada'
          this.statusTarget.classList.add('text-success')
          this.statusTarget.classList.remove('text-danger')
        }
      } else {
        if (this.hasStatusTarget) {
          this.statusTarget.textContent = 'Erro ao atualizar localização'
          this.statusTarget.classList.add('text-danger')
          this.statusTarget.classList.remove('text-success')
        }
      }
    })
  }

  startLocationUpdates() {
    this.updateInterval = setInterval(() => {
      fetch(this.showUrl)
        .then(response => response.json())
        .then(data => {
          if (data.latitude && data.longitude) {
            const event = new CustomEvent('vehicle-location-update', {
              detail: {
                lat: data.latitude,
                lng: data.longitude
              }
            })

            document.dispatchEvent(event)
          }
        })
    }, 10000) // A cada 10 segundos
  }

  disconnect() {
    if (this.trackingInterval) {
      clearInterval(this.trackingInterval)
    }

    if (this.updateInterval) {
      clearInterval(this.updateInterval)
    }
  }

  get updateUrl() {
    return this.element.dataset.updateUrl
  }

  get showUrl() {
    return this.element.dataset.showUrl
  }

  get routeId() {
    return this.element.dataset.routeId
  }

  get isDriver() {
    return this.element.dataset.isDriver === 'true'
  }

  get csrfToken() {
    return document.querySelector('meta[name="csrf-token"]').content
  }
}
