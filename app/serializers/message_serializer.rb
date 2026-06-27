class MessageSerializer
  def self.serialize(message)
    {
      message_id: message.id,
      content: message.content,
      sender_id: message.user_id,
      recipient_id: message.recipient_id,
      listing_id: message.rv_listing_id,
      sent_at: message.created_at
    }
  end

  def self.serialize_collection(messages)
    messages.map { |m| serialize(m) }
  end
end
