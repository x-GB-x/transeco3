module Admin
  class UsersController < ApplicationController
    before_action :authenticate_user!
    before_action :authorize_admin
    before_action :set_user, only: [:show, :edit, :update, :destroy]

    def index
      @users = User.all.order(:name)
    end

    def show
      @attendances = @user.attendances.order(date: :desc, time: :desc).limit(10)
    end

    def new
      @user = User.new
    end

    def create
      @user = User.new(user_params)
      @user.password = SecureRandom.hex(8) # Senha aleatória temporária

      if @user.save
        # Enviar email com instruções para definir senha
        # UserMailer.welcome_email(@user).deliver_later

        redirect_to admin_user_path(@user), notice: 'Usuário criado com sucesso.'
      else
        render :new
      end
    end

    def edit
    end

    def update
      if user_params[:password].blank?
        params_without_password = user_params.except(:password, :password_confirmation)
        if @user.update(params_without_password)
          redirect_to admin_user_path(@user), notice: 'Usuário atualizado com sucesso.'
        else
          render :edit
        end
      else
        if @user.update(user_params)
          redirect_to admin_user_path(@user), notice: 'Usuário atualizado com sucesso.'
        else
          render :edit
        end
      end
    end

    def destroy
      @user.destroy
      redirect_to admin_users_path, notice: 'Usuário excluído com sucesso.'
    end

    def import
      if params[:file].present?
        begin
          result = UserImportService.import(params[:file])
          redirect_to admin_users_path, notice: "Importação concluída: #{result[:success]} sucesso, #{result[:errors]} erros."
        rescue => e
          redirect_to admin_users_path, alert: "Erro na importação: #{e.message}"
        end
      else
        redirect_to admin_users_path, alert: "Nenhum arquivo selecionado."
      end
    end

    def export
      @users = User.where(role: 'student')
      respond_to do |format|
        format.csv do
          headers['Content-Disposition'] = "attachment; filename=\"alunos-#{Date.today}.csv\""
          headers['Content-Type'] ||= 'text/csv'
        end
      end
    end

    private

    def set_user
      @user = User.find(params[:id])
    end

    def user_params
      params.require(:user).permit(:name, :email, :role, :password, :password_confirmation)
    end

    def authorize_admin
      unless current_user.admin?
        redirect_to root_path, alert: 'Acesso não autorizado.'
      end
    end
  end
end
