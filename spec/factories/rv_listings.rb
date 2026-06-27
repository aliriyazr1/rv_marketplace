FactoryBot.define do
  factory :rv_listing do
    sequence(:title) { |n| "RV Listing #{n}" }
    description { 'A great RV' }
    location { 'Sydney' }
    price_per_day { 100 }
    association :user
  end
end
