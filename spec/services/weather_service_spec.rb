require 'rails_helper'

RSpec.describe WeatherService do
  let(:latitude) { 37.3318 }
  let(:longitude) { -122.0312 }
  let(:service) { described_class.new(latitude, longitude) }

  describe '#fetch_forecast' do
    context 'when API request is successful' do
      let(:points_response) do
        {
          "properties" => {
            "forecast" => "https://api.weather.gov/gridpoints/MTR/95,105/forecast",
            "forecastHourly" => "https://api.weather.gov/gridpoints/MTR/95,105/forecast/hourly",
            "gridX" => 95,
            "gridY" => 105
          }
        }
      end

      let(:forecast_response) do
        {
          "properties" => {
            "periods" => [
              {
                "number" => 1,
                "name" => "Today",
                "temperature" => 68,
                "temperatureUnit" => "F",
                "windSpeed" => "5 mph",
                "windDirection" => "SW",
                "shortForecast" => "Partly Cloudy",
                "detailedForecast" => "Partly cloudy with a high near 68"
              },
              {
                "number" => 2,
                "name" => "Tonight",
                "temperature" => 52,
                "temperatureUnit" => "F",
                "windSpeed" => "3 mph",
                "windDirection" => "W",
                "shortForecast" => "Clear",
                "detailedForecast" => "Clear with a low around 52"
              }
            ]
          }
        }
      end

      let(:hourly_response) do
        {
          "properties" => {
            "periods" => [
              {
                "number" => 1,
                "temperature" => 65,
                "temperatureUnit" => "F",
                "windSpeed" => "5 mph",
                "windDirection" => "SW",
                "shortForecast" => "Partly Cloudy"
              }
            ]
          }
        }
      end

      before do
        allow(service).to receive(:fetch_points).and_return(points_response)
        forecast_double = double(
          success?: true, 
          body: forecast_response.to_json
        )
        hourly_double = double(
          success?: true,
          body: hourly_response.to_json
        )
        allow(HTTParty).to receive(:get).with(points_response["properties"]["forecast"]).and_return(forecast_double)
        allow(HTTParty).to receive(:get).with(points_response["properties"]["forecastHourly"]).and_return(hourly_double)
      end

      it 'returns forecast data' do
        result = service.fetch_forecast

        expect(result).to include(
          current_temperature: 65,
          temperature_unit: "F",
          current_conditions: "Partly Cloudy",
          wind_speed: "5 mph",
          wind_direction: "SW",
          today_high: 68,
          today_low: 52,
          detailed_forecast: "Partly cloudy with a high near 68"
        )
        expect(result[:extended_forecast].length).to eq(2)
      end
    end

    context 'when API request fails' do
      before do
        allow(service).to receive(:fetch_points).and_raise(
          WeatherService::WeatherServiceError.new("API request failed")
        )
      end

      it 'raises WeatherServiceError' do
        expect { service.fetch_forecast }.to raise_error(
          WeatherService::WeatherServiceError,
          "Weather service error: API request failed"
        )
      end
    end
  end
end