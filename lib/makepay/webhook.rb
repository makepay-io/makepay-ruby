require "openssl"

module MakePay
  module Webhook
    module_function

    def verify!(payload, signature, secret)
      raise WebhookVerificationError, "webhook secret is required" if secret.to_s.empty?
      raise WebhookVerificationError, "webhook signature is required" if signature.to_s.empty?

      expected = OpenSSL::HMAC.hexdigest("SHA256", secret, payload.to_s)
      received = signature.to_s.start_with?("sha256=") ? signature.to_s.delete_prefix("sha256=") : signature.to_s

      unless secure_compare(expected, received)
        raise WebhookVerificationError, "webhook signature verification failed"
      end

      true
    end

    def valid?(payload, signature, secret)
      verify!(payload, signature, secret)
    rescue WebhookVerificationError
      false
    end

    def secure_compare(expected, received)
      return false unless expected.bytesize == received.bytesize

      expected_bytes = expected.bytes
      received_bytes = received.bytes
      result = 0
      expected_bytes.each_index do |index|
        result |= expected_bytes[index] ^ received_bytes[index]
      end
      result.zero?
    end
  end
end
