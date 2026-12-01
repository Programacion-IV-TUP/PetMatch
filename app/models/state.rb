class State < ApplicationRecord
  has_many :cities, dependent: :restrict_with_error

  validates :name, presence: true, uniqueness: { case_sensitive: false }
end

