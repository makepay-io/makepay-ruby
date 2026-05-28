require "test_helper"

class WebhookTest < Minitest::Test
  def test_valid_signature
    payload = '{"id":"evt_123","type":"payment.paid"}'
    secret = "secret"
    signature = OpenSSL::HMAC.hexdigest("SHA256", secret, payload)

    assert MakePay::Webhook.valid?(payload, signature, secret)
    assert MakePay::Webhook.valid?(payload, "sha256=#{signature}", secret)
  end

  def test_invalid_signature
    refute MakePay::Webhook.valid?("{}", "bad", "secret")
  end
end
