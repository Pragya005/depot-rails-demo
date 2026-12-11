namespace :users do
  desc "Mark a existing user as admin using email"
  task :make_admin, [ :email ] => :environment do |task, args|
    if args[:email].nil?
      puts "Please provide an email address. Usage: rake users:make_admin[email]"
      exit 1
    end
    user = User.find_by(email_address: args[:email])
    if user
      user.update(role: "admin")
      puts "User #{user.email_address} has been marked as admin."
    else
      puts "User with email #{args[:email]} not found."
    end
  end
end
