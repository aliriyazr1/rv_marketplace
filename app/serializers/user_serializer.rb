class UserSerializer
  def self.serialize(user)
    {
      user_id: user.id,
      name: user.name,
      email: user.email
    }
  end

  def self.serialize_collection(users)
    users.map { |u| serialize(u) }
  end
end
