class WeatherCacheService
  CACHE_DURATION = 30.minutes
  
  def initialize(zip_code)
    @zip_code = zip_code
    @cache_key = "weather_forecast_#{@zip_code}"
  end
  
  def fetch
    cached_data = Rails.cache.read(@cache_key)
    
    # Return cached data with indicator
    return cached_data.merge(from_cache: true) if cached_data

    nil
  end
  
  def store(weather_data)
    # Add cache indicator
    data_to_cache = weather_data.merge(
      from_cache: false
    )
    
    Rails.cache.write(@cache_key, data_to_cache, expires_in: CACHE_DURATION)
    data_to_cache
  end
end