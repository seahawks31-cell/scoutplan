# Demo troop for trying Scoutplan in a codespace. Safe to run more than once.
Flipper.enable(:deliver_email)
Flipper.enable(:digest)
Flipper.enable(:messages) # Messages in the top menu (emails land in the test inbox, port 1080)

unit = Unit.find_by(name: "Demo Troop") ||
       Unit.create!(name: "Demo Troop", location: "Chicago, IL", email: "demo-troop@example.com")
unit.settings(:communication).update!(digest: "true")

user = User.find_or_initialize_by(email: "admin@example.com")
user.assign_attributes(first_name: "Demo", last_name: "Admin", password: "scoutplan123")
user.save!

membership = unit.unit_memberships.find_or_initialize_by(user: user)
membership.assign_attributes(role: "admin", status: "active", member_type: "adult")
membership.save!

category = unit.event_categories.first || unit.event_categories.create!(name: "Troop Meeting")

[["Troop Meeting", 2.days], ["Fall Campout", 5.days], ["Service Project", 12.days]].each do |title, offset|
  next if unit.events.exists?(title: title)

  starts = (Time.current + offset).change(hour: 19)
  unit.events.create!(title: title, starts_at: starts, ends_at: starts + 2.hours,
                      status: "published", event_category: category)
end

paths = Rails.application.routes.url_helpers
puts "Demo troop ready. After signing in, go to #{paths.unit_automated_messages_path(unit)}"

# --- Time slots demo: a fundraiser with three slots, each needing 2 adults and 2 youth ------
Flipper.enable(:headcount_limit, unit)

def demo_member(unit, first, last, type)
  user = User.find_or_initialize_by(email: "#{first.downcase}.#{last.downcase}@example.com")
  user.assign_attributes(first_name: first, last_name: last, password: SecureRandom.hex(12)) if user.new_record?
  user.save!
  membership = unit.unit_memberships.find_or_initialize_by(user: user)
  membership.assign_attributes(role: "member", status: "active", member_type: type)
  membership.save!
  membership
end

people = {
  adults: [%w[Pat Rivera], %w[Sam Chen], %w[Jordan Lee], %w[Casey Novak]].map { |f, l| demo_member(unit, f, l, "adult") },
  youth:  [%w[Alex Rivera], %w[Riley Chen], %w[Max Lee], %w[Ben Novak]].map { |f, l| demo_member(unit, f, l, "youth") }
}

Time.use_zone(unit.time_zone) do
  day = (Time.zone.today + 6.days)
  at = ->(hour) { Time.zone.local(day.year, day.month, day.day, hour) }

  fundraiser = unit.events.find_by(title: "Popcorn Fundraiser") ||
               unit.events.create!(title: "Popcorn Fundraiser", starts_at: at.(8), ends_at: at.(17),
                                   status: "published", requires_rsvp: true, event_category: category)
  if fundraiser.event_shifts.none?
    [[8, 11], [11, 15], [15, 17]].each do |from, to|
      fundraiser.event_shifts.create!(starts_at: at.(from), ends_at: at.(to),
                                      min_headcount_adult: 2, min_headcount_youth: 2)
    end
  end

  morning, midday, afternoon = fundraiser.event_shifts.to_a
  signups = {
    people[:adults][0] => [morning, midday], people[:adults][1] => [morning],
    people[:youth][0] => [morning, midday, afternoon], people[:youth][1] => [morning],
    people[:adults][2] => [afternoon], people[:youth][2] => [midday]
  }
  signups.each do |member, shifts|
    rsvp = fundraiser.event_rsvps.find_or_initialize_by(unit_membership: member)
    # The admin answers for everyone: a youth answering for themselves stays pending until a
    # parent approves, and pending sign-ups don't count toward a slot's minimum.
    rsvp.update!(respondent: membership, response: "accepted", event_shift_ids: shifts.map(&:id))
  end
  puts "Popcorn Fundraiser: 8-11 is fully staffed, 11-3 needs 1 adult, 3-5 needs 1 adult + 1 youth."
end

# --- Draft markers demo: one draft event so the DRAFT badge shows in the agenda and calendar ----
Time.use_zone(unit.time_zone) do
  unless unit.events.exists?(title: "Klondike Derby (planning)")
    starts = (Time.zone.today + 9.days).in_time_zone.change(hour: 9)
    unit.events.create!(title: "Klondike Derby (planning)", starts_at: starts, ends_at: starts + 6.hours,
                        status: "draft", event_category: category)
  end
end

# --- Who's Going demo: turned on, so the Popcorn Fundraiser shows who's going -----------------
# (Turn it off or on again under Settings > Policies.)
unit.update!(show_attendees: true)

# --- Tags demo: patrols as tags, so the Members page can filter and group by them -------------
{ "Eagle Patrol" => %w[alex.rivera riley.chen], "Hawk Patrol" => %w[max.lee ben.novak] }.each do |patrol, emails|
  emails.each do |email|
    member = unit.unit_memberships.joins(:user).find_by(users: { email: "#{email}@example.com" })
    next unless member

    member.tag_list.add(patrol)
    member.save!
  end
end
unit.save_member_tag_names!(unit.saved_member_tag_names | ["Eagle Patrol", "Hawk Patrol", "Wolf Patrol"])
puts "Who's Going is on, and the four demo scouts are tagged Eagle Patrol or Hawk Patrol."
