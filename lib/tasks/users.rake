namespace :users do
  desc "Mark a existing user as admin using email"
  task :make_admin, [ :email ] => :environment do |task, args|
    if args[:email].nil?
      abort "Please provide an email address. Usage: rake users:make_admin[email]"
    end
    user = User.find_by(email_address: args[:email])
    abort "User with email #{args[:email]} not found." if user.nil?
    if user.update(role: "admin")
      puts "User #{user.email_address} has been marked as admin."
    else
      puts user.errors.full_messages
    end
  end

  desc "Send a consolidated summary email of all orders and items to each user"
  task send_order_summaries: :environment do
    users = User.includes(orders: { line_items: :product })
    users.find_each do |user|
      UserMailer.order_summary(user).deliver_now
      puts "Sent order summary to #{user.email_address} (#{user.preferred_language})"
    end

    puts "Finished! Sent consolidated order summary email(s) to all users."
  end
end
