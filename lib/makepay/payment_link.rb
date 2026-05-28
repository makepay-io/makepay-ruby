module MakePay
  class PaymentLink
    attr_reader :checkout_url, :session_id, :payment_id, :raw

    def initialize(payload)
      @raw = payload
      @checkout_url = payload["checkoutUrl"] || payload[:checkoutUrl]
      @session_id = payload["sessionId"] || payload[:sessionId]
      @payment_id = payload["paymentId"] || payload[:paymentId]
    end

    def valid?
      !checkout_url.to_s.empty?
    end

    def to_s
      checkout_url.to_s
    end
  end
end
