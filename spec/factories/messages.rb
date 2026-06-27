FactoryBot.define do
  factory :message do
    content { 'Hello, is this available?' }
    association :user
    association :rv_listing
    association :recipient, factory: :user
  end
end
