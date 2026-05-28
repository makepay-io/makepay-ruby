require "makepay/version"
require "makepay/errors"

module MakePay
  DEFAULT_API_BASE_URL = "https://api.makepay.io"
end

require "makepay/client"
require "makepay/payment_link"
require "makepay/webhook"
