class Home < ApplicationRecord
  belongs_to :user
  has_many :cats, dependent: :destroy
  has_many :visits, dependent: :destroy

  validates :name, presence: true, length: { maximum: 50 }
  validates :address, length: { maximum: 255 }, allow_nil: true
end
