class Category < ApplicationRecord
  has_many :places, dependent: :nullify
end

