class Admin::PlacesController < Admin::BaseController
  before_action :set_place, only: %i[edit update]

  def index
    @confirmed_filter = normalize_confirmed_filter(params[:confirmed])

    @places =
      Place
        .includes(:category)
        .then { |rel| apply_confirmed_filter(rel, @confirmed_filter) }
        .order(created_at: :desc)
  end

  def edit
  end

  def update
    if @place.update(place_params)
      redirect_to admin_places_path, notice: "Place updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private

  def set_place
    @place = Place.find(params[:id])
  end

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
      :longitude,
      :confirmed
    )
  end

  def normalize_confirmed_filter(value)
    case value
    when "true", true
      true
    when "false", false
      false
    else
      :all
    end
  end

  def apply_confirmed_filter(rel, confirmed_filter)
    return rel if confirmed_filter == :all

    rel.where(confirmed: confirmed_filter)
  end
end

