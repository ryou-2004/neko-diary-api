FactoryBot.define do
  factory :home_membership do
    user { nil }
    home { nil }
    ownable { false }
    last_accessed_at { "2025-11-24 08:23:42" }
  end
end
