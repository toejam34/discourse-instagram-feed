# frozen_string_literal: true

module Jobs
  class UpdateInstagramFeed < ::Jobs::Scheduled
    every 30.minutes
    cluster_concurrency 1

    def execute(_args)
      return if !SiteSetting.instagram_feed_enabled
      return if SiteSetting.instagram_feed_account_id.blank?
      return if SiteSetting.instagram_feed_token.blank?
      return if DiscourseInstagramFeed::State.warned?

      topic = Topic.find_by(id: SiteSetting.instagram_feed_topic_id)
      return if topic.nil?

      client =
        DiscourseInstagramFeed::Client.new(
          SiteSetting.instagram_feed_account_id,
          SiteSetting.instagram_feed_token,
        )
      DiscourseInstagramFeed::Publisher.publish(client.media, topic)
    rescue DiscourseInstagramFeed::Client::TokenError
      warn_admins
    rescue DiscourseInstagramFeed::Client::Error => e
      Rails.logger.warn("Instagram feed: #{e.message}")
    end

    private

    # Asks once. Entering a new token starts the feed again.
    def warn_admins
      PostCreator.create!(
        Discourse.system_user,
        title: I18n.t("instagram_feed.warning_title"),
        raw: I18n.t("instagram_feed.warning_body", base_url: Discourse.base_url),
        archetype: Archetype.private_message,
        target_group_names: Group[:admins].name,
        skip_validations: true,
      )
      DiscourseInstagramFeed::State.warned = true
    end
  end
end
