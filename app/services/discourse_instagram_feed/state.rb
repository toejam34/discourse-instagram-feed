# frozen_string_literal: true

module DiscourseInstagramFeed
  # What the plugin has to remember between runs.
  class State
    class << self
      def topic_id
        get("topic_id")
      end

      def topic_id=(id)
        set("topic_id", id)
      end

      # When the newest Instagram post already in the topic was published.
      def last_posted_at
        get("last_posted_at")&.then { |time| Time.zone.parse(time) }
      end

      def last_posted_at=(time)
        set("last_posted_at", time.iso8601)
      end

      def token_changed_at
        get("token_changed_at")&.then { |time| Time.zone.parse(time) }
      end

      def token_changed
        set("token_changed_at", Time.zone.now.iso8601)
        self.warned = false
      end

      def warned?
        get("warned") == true
      end

      def warned=(value)
        set("warned", value)
      end

      private

      def get(key)
        PluginStore.get(PLUGIN_NAME, key)
      end

      def set(key, value)
        PluginStore.set(PLUGIN_NAME, key, value)
      end
    end
  end
end
