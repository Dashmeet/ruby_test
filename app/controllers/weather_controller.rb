class WeatherController < ApplicationController
  def new
    # Display the address input form
  end

  def show
    @address = params[:address]
    
    if @address.blank?
      flash[:alert] = "Please enter an address"
      redirect_to new_weather_path and return
    end
    
    begin
      # Step 1: Geocode the address
      geocoding_service = GeocodingService.new(@address)
      location_data = geocoding_service.geocode
      
      # Step 2: Check cache using zip code
      cache_service = WeatherCacheService.new(location_data[:zip_code])
      @weather_data = cache_service.fetch
      
      if @weather_data.nil?
        # Step 3: Fetch fresh weather data if not cached
        weather_service = WeatherService.new(
          location_data[:latitude], 
          location_data[:longitude]
        )
        weather_data = weather_service.fetch_forecast
        
        # Store in cache with location data
        @weather_data = cache_service.store(
          weather_data.merge(location: location_data)
        )
      end
      
      render :show
    rescue GeocodingService::GeocodingError => e
      Rails.logger.error "Geocoding error: #{e.message}"
      flash[:alert] = e.message
      redirect_to new_weather_path
    rescue WeatherService::WeatherServiceError => e
      Rails.logger.error "Weather service error: #{e.message}"
      flash[:alert] = e.message
      redirect_to new_weather_path
    rescue StandardError => e
      Rails.logger.error "Unexpected error: #{e.class} - #{e.message}"
      flash[:alert] = "An unexpected error occurred: #{e.message}"
      redirect_to new_weather_path
    end
  end
end