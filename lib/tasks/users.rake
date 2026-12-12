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
end
