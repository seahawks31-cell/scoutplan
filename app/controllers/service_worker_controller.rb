# Serves the web app manifest and the service worker that make Scoutplan installable
# (Add to Home Screen on phones, Install app in desktop Chrome and Edge).
class ServiceWorkerController < ApplicationController
  SCRIPT = Rails.root.join("app/views/service_worker/service-worker.js").read.freeze

  protect_from_forgery except: :service_worker
  skip_before_action :authenticate_user!

  def service_worker
    response.headers["Service-Worker-Allowed"] = "/"
    response.headers["Cache-Control"] = "no-cache"
    render plain: SCRIPT, content_type: "text/javascript"
  end

  def manifest; end
end
