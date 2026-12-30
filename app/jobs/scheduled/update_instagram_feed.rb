# frozen_string_literal: true

module Jobs
  class UpdateInstagramFeed < ::Jobs::Scheduled
    every 30.minutes
    cluster_concurrency 1

    # Tokens last 60 days. Renewing weekly leaves plenty of time if Instagram is down.
    RENEW_AFTER = 7.days

    def execute(_args)
      return if !SiteSetting.instagram_feed_enabled
      return if SiteSetting.instagram_feed_token.blank?
      return if SiteSetting.instagram_feed_category.blank?
      return if DiscourseInstagramFeed::State.warned?

      client = DiscourseInstagramFeed::Client.new(SiteSetting.instagram_feed_token)
      DiscourseInstagramFeed::Publisher.publish(client.media)
      renew_token(client)
    rescue DiscourseInstagramFeed::Client::TokenError
      warn_admins
    rescue DiscourseInstagramFeed::Client::Error => e
      Rails.logger.warn("Instagram feed: #{e.message}")
    end

    private

    def renew_token(client)
      changed_at = DiscourseInstagramFeed::State.token_changed_at
      return if changed_at && changed_at > RENEW_AFTER.ago

      token = client.renewed_token
      return if token.blank?

      SiteSetting.instagram_feed_token = token
      # Instagram can return the same token, and then the setting doesn't change.
      DiscourseInstagramFeed::State.token_changed
    end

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
