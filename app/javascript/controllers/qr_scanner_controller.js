// app/javascript/controllers/qr_scanner_controller.js
import { Controller } from "@hotwired/stimulus"
import { Html5QrcodeScanner } from "html5-qrcode"

export default class extends Controller {
  static targets = ["reader", "result"]

  connect() {
    this.scanner = new Html5QrcodeScanner(
      this.readerTarget.id,
      { fps: 10, qrbox: 250 }
    )

    this.scanner.render((qrCodeMessage) => {
      this.handleQrCode(qrCodeMessage)
    })
  }

  handleQrCode(qrCodeMessage) {
    this.resultTarget.innerHTML = '<p class="alert alert-info">QR Code detectado! Processando...</p>'

    fetch(this.attendanceUrl, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'X-CSRF-Token': this.csrfToken
      },
      body: JSON.stringify({
        qr_code: qrCodeMessage,
        route_id: this.routeId
      })
    })
    .then(response => response.json())
    .then(data => {
      if (data.success) {
        this.resultTarget.innerHTML = `
          <div class="alert alert-success">
            <p>Presença registrada com sucesso!</p>
            <p>Aluno: ${data.user_name}</p>
            <p>Data/Hora: ${data.timestamp}</p>
          </div>
        `
      } else {
        this.resultTarget.innerHTML = `
          <div class="alert alert-danger">
            <p>Erro: ${data.error}</p>
          </div>
        `
      }
    })
  }

  disconnect() {
    if (this.scanner) {
      this.scanner.clear()
    }
  }

  get attendanceUrl() {
    return this.element.dataset.attendanceUrl
  }

  get routeId() {
    return this.element.dataset.routeId
  }

  get csrfToken() {
    return document.querySelector('meta[name="csrf-token"]').content
  }
}
