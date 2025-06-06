class WeatherService
  include HTTParty
  
  class WeatherServiceError < StandardError; end
  
  def initialize(latitude, longitude)
    @latitude = latitude
    @longitude = longitude
  end
  
  def fetch_forecast
    # Step 1: Get the grid coordinates from lat/lon
    points_response = fetch_points
    
    # Step 2: Get the forecast using the grid coordinates
    forecast_url = points_response["properties"]["forecast"]
    forecast_hourly_url = points_response["properties"]["forecastHourly"]
    
    # Check if URLs are present
    if forecast_url.nil? || forecast_hourly_url.nil?
      raise WeatherServiceError, "Unable to get forecast URLs from Weather.gov"
    end
    
    # Get both daily and hourly forecasts
    forecast_response = HTTParty.get(forecast_url)
    hourly_response = HTTParty.get(forecast_hourly_url)
    
    if forecast_response.success? && hourly_response.success?
      parse_forecast_data(forecast_response, hourly_response)
    else
      raise WeatherServiceError, "Failed to fetch forecast data"
    end
  rescue HTTParty::Error, StandardError => e
    raise WeatherServiceError, "Weather service error: #{e.message}"
  end
  
  private
  
  def fetch_points
    url = "https://api.weather.gov/points/#{@latitude},#{@longitude}"
    response = HTTParty.get(url)
    
    if response.success? && response.parsed_response["properties"]
      JSON(response)
    else
      raise WeatherServiceError, "Failed to fetch location data from Weather.gov"
    end
  rescue StandardError => e
    raise WeatherServiceError, "Failed to fetch location data from Weather.gov: #{e.message}"
  end
  
  def parse_forecast_data(forecast_response, hourly_response)
    forecast_data = JSON(forecast_response.body)
    hourly_data = JSON(hourly_response.body)

    current_period = hourly_data["properties"]["periods"].first
    today_forecast = forecast_data["properties"]["periods"].first
    tonight_forecast = forecast_data["properties"]["periods"][1]
    
    {
      current_temperature: current_period["temperature"],
      temperature_unit: current_period["temperatureUnit"],
      current_conditions: current_period["shortForecast"],
      wind_speed: current_period["windSpeed"],
      wind_direction: current_period["windDirection"],
      today_high: today_forecast["temperature"],
      today_low: tonight_forecast["temperature"],
      detailed_forecast: today_forecast["detailedForecast"],
      extended_forecast: forecast_data["properties"]["periods"].take(7)
    }
  end
end