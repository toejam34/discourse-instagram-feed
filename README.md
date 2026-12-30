# Discourse Instagram Feed

Adds new posts from the forum's own Instagram account to a topic you choose. Each
post is Instagram's own embed, so nothing is copied to the forum and the credit stays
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
   Assign it the app (Test app) and the Instagram account or its Facebook Page
   (Insights). It doesn't need to manage anything.
3. Generate a token that never expires for that system user and app, with the permissions
   `instagram_basic`, `pages_show_list` and `pages_read_engagement`. Meta shows
   it once, so keep it private.
4. On the forum, search the admin settings for `instagram_feed`. Enter:
   - the account's ID, shown under Accounts > Instagram accounts in the
     portfolio's settings
   - the token
   - the number of the topic, which is the last part of its address
5. Turn on `instagram_feed_enabled`.

Nothing is added if the topic is deleted. Choose another one to carry on.
