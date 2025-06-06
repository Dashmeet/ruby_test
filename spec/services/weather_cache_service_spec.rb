require 'rails_helper'

RSpec.describe WeatherCacheService do
  let(:zip_code) { "95014" }
  let(:service) { described_class.new(zip_code) }
  let(:cache_key) { "weather_forecast_#{zip_code}" }

  describe '#fetch' do
    context 'when data is cached' do
      let(:cached_data) do
        {
          temperature: 72,
          conditions: "Sunny",
          from_cache: true
        }
      end

      before do
        Rails.cache.write(cache_key, cached_data, expires_in: 30.minutes)
      end

      after do
        Rails.cache.delete(cache_key)
      end

      it 'returns cached data' do
        result = service.fetch
        expect(result).to eq(cached_data)
        expect(result[:from_cache]).to be true
      end
    end

    context 'when cache has expired' do
      let(:expired_data) do
        {
          temperature: 68,
          conditions: "Cloudy",
          from_cache: true
        }
      end

      before do
        # Write data that will expire immediately
        Rails.cache.write(cache_key, expired_data, expires_in: 0.001.seconds)
        sleep 0.01 # Wait for expiration
      end

      it 'returns nil' do
        result = service.fetch
        expect(result).to be_nil
      end
    end
  end

  describe '#store' do
    let(:weather_data) do
      {
        current_temperature: 75,
        current_conditions: "Partly Cloudy",
        wind_speed: "10 mph",
        wind_direction: "NW"
      }
    end

    before do
      Rails.cache.delete(cache_key)
    end

    after do
      Rails.cache.delete(cache_key)
    end

    it 'stores data in cache' do
      result = service.store(weather_data)
      cached = Rails.cache.read(cache_key)
      expect(cached).to be_present
      expect(result[:from_cache]).to be false
      expect(result).to include(weather_data)
    end

    it 'sets expiration to 30 minutes' do
      Timecop.freeze do
        service.store(weather_data)
        
        Timecop.travel(29.minutes) do
          expect(Rails.cache.read(cache_key)).to be_present
        end
        
        Timecop.travel(31.minutes) do
          expect(Rails.cache.read(cache_key)).to be_nil
        end
      end
    end
  end
end