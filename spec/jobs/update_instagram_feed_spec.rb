# frozen_string_literal: true

describe Jobs::UpdateInstagramFeed do
  fab!(:category)

  let(:state) { DiscourseInstagramFeed::State }
  let(:topic) { Topic.find(state.topic_id) }
  let(:media_url) { %r{\Ahttps://graph\.instagram\.com/me/media\?} }
  let(:renew_url) { %r{\Ahttps://graph\.instagram\.com/refresh_access_token\?} }

  # A method, because a subject would run the job only once per example.
  def run
    described_class.new.execute({})
  end

  def item(code, hours_ago, caption: nil)
    {
      id: code,
      caption: caption,
      permalink: "https://www.instagram.com/reel/#{code}/",
      timestamp: hours_ago.hours.ago.strftime("%Y-%m-%dT%H:%M:%S+0000"),
      username: "our_account",
    }
  end

  def stub_media(*items)
    stub_request(:get, media_url).to_return(status: 200, body: { data: items }.to_json)
  end

  before do
    SiteSetting.instagram_feed_enabled = true
    SiteSetting.instagram_feed_category = category.id.to_s
    SiteSetting.instagram_feed_token = "first-token"
    SiteSetting.instagram_feed_first_posts = 2
  end

  it "makes the topic with the most recent posts, oldest first" do
    stub_media(item("Third", 1), item("Second", 2), item("First", 3))

    run

    expect(topic.category).to eq(category)
    replies = topic.posts.where("post_number > 1").order(:post_number).pluck(:raw)
    expect(replies.size).to eq(2)
    expect(replies[0]).to include("/reel/Second/")
    expect(replies[1]).to include("/reel/Third/")
  end

  it "adds only new posts afterwards" do
    stub_media(item("B", 2), item("A", 3), item("Skipped", 4))
    run
    stub_media(item("C", 1), item("B", 2), item("A", 3), item("Skipped", 4))

    expect { run }.to change { topic.posts.count }.by(1)
    expect(topic.ordered_posts.last.raw).to include("/reel/C/")
    expect { run }.not_to change { Post.count }
  end

  it "links to the owner of a reshared post without mentioning a member" do
    stub_media(item("A", 1, caption: "Get @reshare_app • @red_renault_11 Nice. @someone"))

    run

    cooked = topic.ordered_posts.last.cooked
    expect(cooked).to include('data-wrap="instagram-post"')
    expect(cooked).to include('href="https://www.instagram.com/red_renault_11/"')
    expect(cooked).to include(">red_renault_11</a>")
    expect(cooked).not_to include("mention")
    expect(cooked).not_to include("Nice")
  end

  it "ignores links that aren't Instagram posts" do
    stub_media(item("A", 1).merge(permalink: "https://example.com/p/A/"))

    expect { run }.not_to change { Post.count }
  end

  it "does nothing until a category is chosen" do
    SiteSetting.instagram_feed_category = ""

    run

    expect(a_request(:get, media_url)).not_to have_been_made
  end

  it "renews a token that is a week old" do
    stub_media
    renew =
      stub_request(:get, renew_url).to_return(
        status: 200,
        body: { access_token: "second-token" }.to_json,
      )

    run
    expect(renew).not_to have_been_requested

    freeze_time 8.days.from_now
    2.times { run }
    expect(renew).to have_been_requested.once
    expect(SiteSetting.instagram_feed_token).to eq("second-token")
  end

  it "tells the admins once when Instagram refuses the token, and restarts with a new one" do
    stub_request(:get, media_url).to_return(status: 400, body: { error: { code: 190 } }.to_json)

    expect { 2.times { run } }.to change { Topic.private_messages.count }.by(1)

    SiteSetting.instagram_feed_token = "new-token"
    expect(state).not_to be_warned
  end

  it "waits for the next run when Instagram is unavailable" do
    stub_request(:get, media_url).to_timeout

    expect { run }.not_to change { Topic.count }
    expect(state).not_to be_warned
  end
end
