class SupportRequestsController < ApplicationController
  def index
    @support_requests = SupportRequest.all
  end

  def update
    support_request = SupportRequest.find_by_id(params[:id])
    return render_object_not_found unless support_request

    support_request.update(response: params.require(:support_request)[:response])
    SupportRequestMailer.respond(support_request).deliver_now
    redirect_to support_requests_path, notice: "Response sent to #{support_request.email}"
  end
end
