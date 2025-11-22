class Home < ApplicationRecord
  belongs_to :user
  has_many :cats, dependent: :destroy
  has_many :visits, dependent: :destroy

  validates :name, presence: true
end
