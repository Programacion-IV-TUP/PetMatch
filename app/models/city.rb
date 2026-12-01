class City < ApplicationRecord
  belongs_to :state
  has_many :addresses, dependent: :restrict_with_error

  validates :name, presence: true, uniqueness: { scope: :state_id, case_sensitive: false }
end
