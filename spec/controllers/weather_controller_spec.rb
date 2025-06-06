require 'rails_helper'

RSpec.describe WeatherController, type: :controller do
  describe 'GET #new' do
    it 'renders new' do
      get :new
      expect(response).to have_http_status(:success)
      expect(response).to render_template(:new)
    end
  end

  describe 'POST #show' do
    let(:address) { "One Infinite Loop, Cupertino, CA 95014" }
    
    context 'with valid address' do
      let(:location_data) do
        {
          latitude: 37.3318,
          longitude: -122.0312,
          city: "Cupertino",
          state: "CA",
          zip_code: "95014",
          country: "US",
          formatted_address: "1 Infinite Loop, Cupertino, CA 95014, USA"
        }
      end

      let(:weather_data) do
        {
          current_temperature: 72,
          temperature_unit: "F",
          current_conditions: "Partly Cloudy",
          wind_speed: "5 mph",
          wind_direction: "SW",
          today_high: 78,
          today_low: 62,
          detailed_forecast: "Partly cloudy with a high near 78",
          extended_forecast: [
            { "name" => "Today", "temperature" => 78, "shortForecast" => "Partly Cloudy" }
          ]
        }
      end

      before do
        geocoding_service = instance_double(GeocodingService)
        allow(GeocodingService).to receive(:new).with(address).and_return(geocoding_service)
        allow(geocoding_service).to receive(:geocode).and_return(location_data)

        cache_service = instance_double(WeatherCacheService)
        allow(WeatherCacheService).to receive(:new).with("95014").and_return(cache_service)
        allow(cache_service).to receive(:fetch).and_return(nil)
        
        weather_service = instance_double(WeatherService)
        allow(WeatherService).to receive(:new).with(37.3318, -122.0312).and_return(weather_service)
        allow(weather_service).to receive(:fetch_forecast).and_return(weather_data)
        
        allow(cache_service).to receive(:store).and_return(
          weather_data.merge(location: location_data, from_cache: false)
        )
      end

      it 'renders and stores data' do
        post :show, params: { address: address }
        expect(response).to have_http_status(:success)
        expect(response).to render_template(:show)
        expect(assigns(:weather_data)).to include(
          current_temperature: 72,
          temperature_unit: "F",
          from_cache: false
        )
        expect(assigns(:address)).to eq(address)
      end
    end

    context 'with cached weather data' do
      let(:location_data) do
        {
          latitude: 37.3318,
          longitude: -122.0312,
          zip_code: "95014",
          formatted_address: "1 Infinite Loop, Cupertino, CA 95014, USA"
        }
      end

      let(:cached_weather_data) do
        {
          current_temperature: 70,
          temperature_unit: "F",
          current_conditions: "Sunny",
          from_cache: true,
          location: location_data
        }
      end

      before do
        geocoding_service = instance_double(GeocodingService)
        allow(GeocodingService).to receive(:new).with(address).and_return(geocoding_service)
        allow(geocoding_service).to receive(:geocode).and_return(location_data)

        cache_service = instance_double(WeatherCacheService)
        allow(WeatherCacheService).to receive(:new).with("95014").and_return(cache_service)
        allow(cache_service).to receive(:fetch).and_return(cached_weather_data)
      end

      it 'uses cached data without calling weather service' do
        expect(WeatherService).not_to receive(:new)
        post :show, params: { address: address }
        expect(assigns(:weather_data)[:from_cache]).to be true
        expect(assigns(:weather_data)[:current_temperature]).to eq(70)
      end
    end
  end
end