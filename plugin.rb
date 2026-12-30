# frozen_string_literal: true

# name: discourse-instagram-feed
# about: Shows new posts from the forum's own Instagram account in one topic, embedded from Instagram
# version: 0.1.0
# authors: TurboRenault
# url: https://github.com/toejam34/discourse-instagram-feed
# required_version: 2027.1.0-latest

enabled_site_setting :instagram_feed_enabled

register_asset "stylesheets/instagram-feed.scss"

module ::DiscourseInstagramFeed
  PLUGIN_NAME = "discourse-instagram-feed"
end

require_relative "lib/discourse_instagram_feed/engine"

after_initialize do
  # Runs for a token the admin enters and for one the plugin renews.
  on(:site_setting_changed) do |name, _old_value, _new_value|
    DiscourseInstagramFeed::State.token_changed if name == :instagram_feed_token
  end
end
