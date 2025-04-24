# app/controllers/qr_code_controller.rb
class QrCodeController < ApplicationController
  before_action :authenticate_user!

  def show
    @user = User.find(params[:user_id])

    # Verificar se o usuário atual pode ver este QR code
    unless current_user.admin? || current_user.id == @user.id
      redirect_to root_path, alert: "Acesso não autorizado"
      return
    end

    @qr_code_data_url = QrCodeService.as_data_url(@user.qr_code)

    respond_to do |format|
      format.html
      format.json { render json: { image_url: @qr_code_data_url } }
    end
  end
end
