# frozen_string_literal: true

module DiscourseInstagramFeed
  class Client
    HOST = "graph.instagram.com"
    FIELDS = "id,caption,permalink,timestamp,username"

    # Instagram refused the token, so only a new one helps.
    class TokenError < StandardError
    end

    # Anything that may go away by itself.
    class Error < StandardError
    end

    def initialize(token)
      @token = token
    end

    def media
      get("/me/media", fields: FIELDS, limit: 25)["data"] || []
    end

    def renewed_token
      get("/refresh_access_token", grant_type: "ig_refresh_token")["access_token"]
    end

    private

    # The token is part of the address, so messages here never include the address.
    def get(path, params)
      query = params.merge(access_token: @token).to_query
      response =
        FinalDestination::HTTP.start(
          HOST,
          443,
          use_ssl: true,
          open_timeout: 5,
          read_timeout: 15,
        ) { |http| http.get("#{path}?#{query}") }

      body = JSON.parse(response.body)
      return body if response.code == "200"

      # 190 is Meta's code for a token that has expired or been withdrawn.
      raise TokenError if body.dig("error", "code") == 190
      raise Error, "Instagram answered #{response.code}"
    rescue JSON::ParserError,
           SocketError,
           SystemCallError,
           Timeout::Error,
           OpenSSL::SSL::SSLError => e
      raise Error, "Instagram can't be reached (#{e.class})"
    end
  end
end
