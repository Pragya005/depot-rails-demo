class OrderMailer < ApplicationMailer
  # Subject can be set in your I18n file at config/locales/en.yml
  # with the following lookup:
  #
  #   en.order_mailer.received.subject
  #
  def received(order)
    @order = order
    @order.products.each do |product|
      next unless product.images.attached?

      first_img = product.images.first
      attachments.inline["#{product.id}_#{first_img.filename}"] = first_img.download

      product.images.drop(1).first(2).each_with_index do |extra_img, idx|
        attachments["#{product.id}_#{extra_img.filename}"] = extra_img.download
      end
    end
    locale = @order.user&.preferred_language || I18n.default_locale
    I18n.with_locale(locale) do
     mail to: order.email, subject: t(".subject", id: @order.id)
    end
  end

  # Subject can be set in your I18n file at config/locales/en.yml
  # with the following lookup:
  #
  #   en.order_mailer.shipped.subject
  #
  def shipped(order)
    @order = order
    mail to: order.email, subject: "Pragmatic Store Order Shipped"
  end

  def ship_date_updated(order)
    @order = order
    mail to: order.email, subject: "Pragmatic Store Order Ship Date Updated"
  end
end
