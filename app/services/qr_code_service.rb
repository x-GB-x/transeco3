require 'rqrcode'

class QrCodeService
  def self.generate(content)
    qrcode = RQRCode::QRCode.new(content)

    # Retornar como PNG
    qrcode.as_png(
      bit_depth: 1,
      border_modules: 4,
      color_mode: ChunkyPNG::COLOR_GRAYSCALE,
      color: 'black',
      file: nil,
      fill: 'white',
      module_px_size: 6,
      resize_exactly_to: false,
      resize_gte_to: false,
      size: 200
    )
  end

  def self.as_data_url(content)
    png = generate(content)
    base64_image = Base64.strict_encode64(png.to_s)
    "data:image/png;base64,#{base64_image}"
  end
end
