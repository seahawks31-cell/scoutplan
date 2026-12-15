#!/usr/bin/env bash
# Runs the tests for the changes being tried here. Pass "all" to run the whole suite.
cd /workspaces/scoutplan
source .devcontainer/env.sh
if [ "${1:-}" = "all" ]; then
  bundle exec rspec
else
  bundle exec rspec spec/requests/installable_app_spec.rb spec/requests/draft_markers_spec.rb spec/models/event_shift_spec.rb spec/requests/event_shifts_spec.rb spec/mailers/weekly_digest_spec.rb spec/jobs/send_weekly_digest_job_spec.rb spec/requests/digest_note_spec.rb spec/features/event_whos_going_spec.rb spec/features/member_tag_filters_spec.rb spec/features/member_tags_settings_spec.rb
fi
