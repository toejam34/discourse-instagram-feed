# Discourse Instagram Feed

Shows new posts from the forum's own Instagram account in one topic. Each post
is Instagram's own embed, so nothing is copied to the forum and the credit stays
with it. If a post is deleted on Instagram, its embed stops working too.

- The forum looks for new posts every 30 minutes.
- When a post was reshared with the Reshare app, a link names the original owner.
- Emails and digests show a link instead of the embed.
- The access token is renewed by itself. If Instagram refuses it, the admins get
  a message.
- Instagram may set its own cookies for people who view the topic.

## Install

1. Add the plugin to the container's yml file, next to your other plugins:

   ```yaml
   - git clone https://github.com/toejam34/discourse-instagram-feed.git
   ```

2. Rebuild the container.

## Connect Instagram

The account must be a Creator or Business account. An app that reads only your
own account needs no review by Meta.

1. In Meta's [developer dashboard](https://developers.facebook.com/apps/), create
   a Business app and add Instagram to it.
2. Open Instagram > API setup with Instagram business login. Add your account if
   it isn't listed, press Generate token and sign in to Instagram.
3. On the forum, search the admin settings for `instagram_feed`. Enter the token,
   choose a category and turn on `instagram_feed_enabled`.

The topic is made when the first posts are added. You can move or rename it. If
you delete it, a new one is made when the next post arrives.
