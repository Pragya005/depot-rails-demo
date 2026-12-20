class UserMailer < ApplicationMailer
  # Subject can be set in your I18n file at config/locales/en.yml
  # with the following lookup:
  #
  #   en.user_mailer.welcome_email.subject
  #
  def welcome_email(user)
    @user = user

    mail(
      to: @user.email_address,
      subject: "Welcome to Depot"
    )
  end

  def order_summary(user)
    @user = user
    @orders = @user.orders.includes(line_items: :product).order(created_at: :desc)
    locale = @user.preferred_language
    I18n.with_locale(locale) do
      mail(to: @user.email_address, subject: t(".subject"))
    end
  end
end
