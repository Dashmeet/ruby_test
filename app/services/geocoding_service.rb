class GeocodingService
  class GeocodingError < StandardError; end
  
  def initialize(address)
    @address = address
  end
  
  def geocode
    results = Geocoder.search(@address)
    
    if results.empty?
      raise GeocodingError, "Unable to find location for the given address"
    end
    
    result = results.first
    
    {
      latitude: result.latitude,
      longitude: result.longitude,
      formatted_address: result.address || @address,
      city: result.city,
      state: result.state_code || result.state,
      zip_code: result.postal_code,
      country: result.country_code || result.country
    }
  rescue StandardError => e
    raise GeocodingError, "Geocoding error: #{e.message}"
  end
end