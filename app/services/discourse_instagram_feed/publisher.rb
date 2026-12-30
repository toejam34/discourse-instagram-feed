# frozen_string_literal: true

module DiscourseInstagramFeed
  # Adds a link for each new Instagram post. The browser turns it into Instagram's own embed.
  class Publisher
    PERMALINK = %r{\Ahttps://www\.instagram\.com/(?:[\w.]+/)?(?:p|reel|tv)/[\w-]+/?\z}
    # The app that reshares a post starts the caption with "Get @reshare_app • @owner".
    RESHARED = /\AGet @?reshare_app\s*•\s*@?([\w.]*\w)/

    def self.publish(media)
      new.publish(media)
    end

    def publish(media)
      new_items(media).each do |item|
        PostCreator.create!(
          Discourse.system_user,
          topic_id: topic(item["username"]).id,
          raw: raw_for(item),
          skip_validations: true,
        )
        State.last_posted_at = published_at(item)
      end
    end

    private

    def new_items(media)
      items =
        media.select { |item| item["permalink"]&.match?(PERMALINK) }.sort_by { published_at(_1) }
      last = State.last_posted_at
      return items.last(SiteSetting.instagram_feed_first_posts) if last.nil?

      items.select { |item| published_at(item) > last }
    end

    def published_at(item)
      Time.zone.parse(item["timestamp"])
    end

    def raw_for(item)
      link = I18n.t("instagram_feed.link")
      raw = "[wrap=instagram-post]\n[#{link}](#{item["permalink"]})\n[/wrap]"

      owner = item["caption"].to_s[RESHARED, 1]
      return raw if owner.blank?

      name = owner.gsub("_", "\\_")
      credit =
        I18n.t("instagram_feed.credit", owner: "[#{name}](https://www.instagram.com/#{owner}/)")
      "#{raw}\n\n#{credit}"
    end

    def topic(username)
      existing = Topic.find_by(id: State.topic_id)
      return existing if existing

      post =
        PostCreator.create!(
          Discourse.system_user,
          title: I18n.t("instagram_feed.topic_title", site: SiteSetting.title),
          raw: I18n.t("instagram_feed.topic_intro", url: "https://www.instagram.com/#{username}/"),
          category: SiteSetting.instagram_feed_category.to_i,
          skip_validations: true,
        )
      State.topic_id = post.topic_id
      post.topic
    end
  end
end
