class PlacesController < ApplicationController

  DEFAULT_PER_PAGE = 10

  def index
    @categories = Category.order(:name)
    @category_id = params[:category_id].presence
    @q = params[:q].to_s.strip.presence

    @places = Place.confirmed.includes(:category).order(name: :asc)

    if @category_id
      @places = @places.where(category_id: @category_id)
    end

    if @q
      like = "%#{@q}%"
      @places = @places.where(
        "places.name LIKE ? OR places.description LIKE ? OR places.address LIKE ? OR places.city LIKE ?",
        like, like, like, like
      )
    end

    @pagy, @places = pagy(@places, limit: DEFAULT_PER_PAGE)
  end

  def new
    @place = Place.new
    @categories = Category.order(:name)
  end

  def create
    @place = Place.new(place_params)
    @categories = Category.order(:name)

    if @place.save
      redirect_to new_place_path, notice: "Thank you! Your place has been submitted."
    else
      render :new, status: :unprocessable_entity
    end
  end

  private

  def place_params
    params.require(:place).permit(
      :name,
      :description,
      :category_id,
      :phone,
      :email,
      :website,
      :address,
      :city,
      :postal_code,
      :latitude,
      :longitude
    )
  end
end

