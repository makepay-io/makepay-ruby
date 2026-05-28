require "json"
require "makepay/errors"
require "net/http"
require "uri"

module MakePay
  class Client
    attr_reader :api_base_url, :api_token, :open_timeout, :read_timeout

    def initialize(api_token:, api_base_url: DEFAULT_API_BASE_URL, open_timeout: 5, read_timeout: 30)
      raise ConfigurationError, "api_token is required" if api_token.to_s.strip.empty?

      @api_token = api_token
      @api_base_url = api_base_url.to_s.sub(%r{/+\z}, "")
      @open_timeout = open_timeout
      @read_timeout = read_timeout
    end

    def create_checkout_session(amount_minor:, currency:, external_id:, description: nil, metadata: {})
      post("/v1/checkout/sessions", {
        amountMinor: amount_minor,
        currency: currency,
        externalId: external_id,
        description: description,
        metadata: metadata
      }.compact)
    end

    def create_payment_link(amount_minor:, currency:, external_id:, description: nil, metadata: {})
      create_checkout_session(
        amount_minor: amount_minor,
        currency: currency,
        external_id: external_id,
        description: description,
        metadata: metadata
      )
    end

    def payment(payment_id)
      get("/v1/payments/#{escape(payment_id)}")
    end

    private

    def get(path)
      request(Net::HTTP::Get.new(uri(path)))
    end

    def post(path, payload)
      request = Net::HTTP::Post.new(uri(path))
      request["Content-Type"] = "application/json"
      request.body = JSON.generate(payload)
      request(request)
    end

    def request(request)
      request["Accept"] = "application/json"
      request["Authorization"] = "Bearer #{api_token}"

      response = http(request.uri).request(request)
      body = response.body.to_s
      parsed = body.empty? ? {} : JSON.parse(body)

      return parsed if response.is_a?(Net::HTTPSuccess)

      message = parsed.is_a?(Hash) ? parsed["message"] || parsed["error"] : nil
      raise APIError.new(message || "MakePay API request failed", status: response.code.to_i, body: body)
    rescue JSON::ParserError => error
      raise APIError.new("MakePay API returned invalid JSON: #{error.message}", body: body)
    end

    def http(uri)
      Net::HTTP.new(uri.host, uri.port).tap do |client|
        client.use_ssl = uri.scheme == "https"
        client.open_timeout = open_timeout
        client.read_timeout = read_timeout
      end
    end

    def uri(path)
      URI("#{api_base_url}#{path}")
    end

    def escape(value)
      URI.encode_www_form_component(value.to_s)
    end
  end
end
