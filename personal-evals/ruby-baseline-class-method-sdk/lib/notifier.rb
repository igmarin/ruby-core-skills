# frozen_string_literal: true

require "sms_gateway"
require_relative "notifier/version"

# Sends SMS notifications through SmsGateway.
class Notifier
  DELIVERY_FAILED = "SMS delivery failed"

  # @param phone [String] E.164 phone number of the recipient.
  def initialize(phone:)
    @phone = phone
  end

  # Sends one SMS to the recipient.
  #
  # @param body [String] message text.
  # @return [Hash] { success: true, response: { message_id: String } } or
  #   { success: false, response: { error: { message: String } } }
  # @raise [SmsGateway::Timeout] when the gateway does not answer in time.
  def deliver(body)
    result = SmsGateway.send_message(to: @phone, body: body)
    { success: true, response: { message_id: result.id } }
  rescue SmsGateway::Timeout
    { success: false, response: { error: { message: DELIVERY_FAILED } } }
  end
end
