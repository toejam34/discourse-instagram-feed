# frozen_string_literal: true

module DiscourseInstagramFeed
  class Client
    HOST = "graph.facebook.com"
    VERSION = "v26.0"
    FIELDS = "id,caption,permalink,timestamp,username"

    # Meta's codes for a token that is invalid (190) or lacks a permission (10, 200).
    TOKEN_CODES = [10, 190, 200].freeze

    # The token can't read the account, so someone has to correct it.
    class TokenError < StandardError
    end

    # Anything that may go away by itself.
    class Error < StandardError
    end

    def initialize(token)
      @token = token
    end

    def media
      get("#{account_id}/media", fields: FIELDS, limit: 25)["data"] || []
    end

    private

    # The token belongs to a system user, who can see only the accounts assigned to it.
    def account_id
      get("me/assigned_instagram_accounts", fields: "id").dig("data", 0, "id") || raise(TokenError)
    end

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
        ) { |http| http.get("/#{VERSION}/#{path}?#{query}") }

      body = JSON.parse(response.body)
      return body if response.code == "200"

      code = body.dig("error", "code")
      raise TokenError if TOKEN_CODES.include?(code)
      raise Error, "Instagram answered #{response.code}, code #{code}"
    rescue JSON::ParserError,
           SocketError,
           SystemCallError,
           Timeout::Error,
           OpenSSL::SSL::SSLError => e
      raise Error, "Instagram can't be reached (#{e.class})"
    end
  end
end
