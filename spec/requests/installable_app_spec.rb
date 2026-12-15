# frozen_string_literal: true

require "rails_helper"

describe "installable web app", type: :request do
  it "serves a manifest whose icons exist" do
    get "/manifest.json"

    expect(response).to have_http_status(:ok)
    manifest = JSON.parse(response.body)
    expect(manifest["display"]).to eq("standalone")
    sizes = manifest["icons"].map { |icon| icon["sizes"] }
    expect(sizes).to include("192x192", "512x512")
    manifest["icons"].each do |icon|
      expect(Rails.public_path.join(icon["src"].delete_prefix("/"))).to exist
    end
  end

  it "serves the service worker as JavaScript without signing in" do
    get "/service-worker.js"

    expect(response).to have_http_status(:ok)
    expect(response.media_type).to eq("text/javascript")
    expect(response.headers["Service-Worker-Allowed"]).to eq("/")
    expect(response.body).to include("addEventListener")
  end
end
