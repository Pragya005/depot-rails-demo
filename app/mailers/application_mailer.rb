class ApplicationMailer < ActionMailer::Base
  default from: "Pragmatic Store <pragmaticstore@gmail.com>", "X-SYSTEM-PROCESS-ID" => -> { Process.pid.to_s }
  layout "mailer"
end
