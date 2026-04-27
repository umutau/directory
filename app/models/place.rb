class Place < ApplicationRecord
  has_paper_trail
  belongs_to :category

  validates :name, presence: true
  validates :category, presence: true

  scope :confirmed, -> { where(confirmed: true) }
end

