// Configure your import map in config/importmap.rb. Read more: https://github.com/rails/importmap-rails
import "@hotwired/turbo-rails"
import "controllers"
import "trix"
import "@rails/actiontext"
import "@fortawesome/fontawesome"
import * as ActiveStorage from "@rails/activestorage"
ActiveStorage.start()

import * as ActionCable from "@rails/actioncable"
ActionCable.logger.enabled = true
import "channels"

FontAwesome.config.mutateApproach = 'sync'

// Lets browsers offer "Install app" / "Add to Home Screen". See ServiceWorkerController.
if ("serviceWorker" in navigator) {
  window.addEventListener("load", () => {
    navigator.serviceWorker.register("/service-worker.js", { scope: "/" }).catch(() => {});
  });
}
