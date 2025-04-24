// app/javascript/controllers/map_controller.js
import { Controller } from "@hotwired/stimulus"
import mapboxgl from "mapbox-gl"

export default class extends Controller {
  static targets = ["map", "pointsList"]

  connect() {
    mapboxgl.accessToken = this.mapboxToken

    this.map = new mapboxgl.Map({
      container: this.mapTarget,
      style: 'https://api.mapbox.com/styles/v1/guibarbosa12/cm9vozjof015r01s66walfjsq.html?title=view&access_token=pk.eyJ1IjoiZ3VpYmFyYm9zYTEyIiwiYSI6ImNtNzlicWw1aTAzZnoybHB3eTZmb2F0cGoifQ.T32TEDaCKz2d08xwWg80jw&zoomwheel=true&fresh=true#2/38/-34',
      zoom: 12
    })

    this.bounds = new mapboxgl.LngLatBounds()
    this.markers = []
    this.vehicleMarker = null

    if (this.hasPointsListTarget) {
      this.initializePoints()
    }
  }

  initializePoints() {
    const points = JSON.parse(this.pointsListTarget.dataset.points)

    points.forEach(point => {
      const marker = new mapboxgl.Marker({ color: '#3498db' })
        .setLngLat([point.lng, point.lat])
        .setPopup(new mapboxgl.Popup().setHTML(`<h3>${point.description}</h3>`))
        .addTo(this.map)

      this.markers.push(marker)
      this.bounds.extend([point.lng, point.lat])
    })

    if (!this.bounds.isEmpty()) {
      this.map.fitBounds(this.bounds, { padding: 50 })
    }
  }

  updateVehicleLocation(event) {
    const { lat, lng } = event.detail

    if (this.vehicleMarker) {
      this.vehicleMarker.setLngLat([lng, lat])
    } else {
      this.vehicleMarker = new mapboxgl.Marker({ color: '#e74c3c' })
        .setLngLat([lng, lat])
        .setPopup(new mapboxgl.Popup().setHTML("<h3>Veículo</h3>"))
        .addTo(this.map)

      this.bounds.extend([lng, lat])
      this.map.fitBounds(this.bounds, { padding: 50 })
    }
  }

  get mapboxToken() {
    return document.querySelector('meta[name="mapbox-token"]').content
  }
}
