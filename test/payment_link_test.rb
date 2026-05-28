require "test_helper"

class PaymentLinkTest < Minitest::Test
  def test_reads_checkout_url
    link = MakePay::PaymentLink.new("checkoutUrl" => "https://checkout.makepay.io/pay/example")

    assert link.valid?
    assert_equal "https://checkout.makepay.io/pay/example", link.to_s
  end
end
