# Discourse Instagram Feed

Shows new posts from the forum's own Instagram account in one topic. Each post
is Instagram's own embed, so nothing is copied to the forum and the credit stays
with it. If a post is deleted on Instagram, its embed stops working too.

- The forum looks for new posts every 30 minutes.
- When a post was reshared with the Reshare app, a link names the original owner.
- Emails and digests show a link instead of the embed.
- If the access token stops working, the admins get a message.
- Instagram may set its own cookies for people who view the topic.

## Install

1. Add the plugin to the container's yml file, next to your other plugins:

   ```yaml
   - git clone https://github.com/toejam34/discourse-instagram-feed.git
   ```

2. Rebuild the container.

## Connect Instagram

The account must be a Creator or Business account in a Meta business portfolio.
An app that reads only your own account needs no review by Meta.

1. In Meta's [developer dashboard](https://developers.facebook.com/apps/), create
   an app with the use case "Manage messaging & content on Instagram" and connect
   it to the portfolio.
2. In the portfolio's settings, open Users > System users and add a system user.
   Assign it the app and the Instagram account. The account needs only view access.
3. Generate a token for that system user and app, with only the `instagram_basic`
   permission. Meta shows it once, so keep it private.
4. On the forum, search the admin settings for `instagram_feed`. Enter the token,
   choose a category and turn on `instagram_feed_enabled`.

The topic is made when the first posts are added. You can move or rename it. If
you delete it, a new one is made when the next post arrives.
