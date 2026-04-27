class McpController < ApplicationController
  DEFAULT_PER_PAGE = 10

  # GET /mcp — same pattern as places#index: form + list on one page (GET, no Turbo POST issues).
  def index
    @text = params[:q].to_s.strip


    @filters =  Rails.cache.fetch("places_filter_from_text_#{@text}", expires_in: 1.day) do
      OpenaiService.new.places_filter_from_text(@text)
    end

    places = apply_places_filters(@filters)
      .includes(:category)
      .order(name: :asc)

    @pagy, @places = pagy(places, limit: DEFAULT_PER_PAGE)
  rescue => e
    flash.now[:alert] = e.message
  end

  private

  def apply_places_filters(filters)
    rel = Place.confirmed

    if filters["city"].present?
      rel = rel.where("city LIKE ?", "%#{filters["city"].to_s.strip}%")
    end

    if filters["category_name"].present?
      category = Category.where("name LIKE ?", "%#{filters["category_name"].to_s.strip}%").order(:name).first
      rel = category ? rel.where(category_id: category.id) : rel.none
    end

    if filters["q"].present?
      q = "%#{filters["q"].to_s.strip}%"
      rel = rel.where(
        "name LIKE ? OR description LIKE ? OR address LIKE ? OR city LIKE ?",
        q, q, q, q
      )
    end

    rel
  end
end
