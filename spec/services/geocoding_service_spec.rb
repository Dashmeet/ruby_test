require 'rails_helper'

RSpec.describe GeocodingService do
  let(:address) { "One Infinite Loop, Cupertino, CA 95014" }
  let(:service) { described_class.new(address) }

  describe '#geocode' do
    context 'when geocoding is successful' do
      let(:geocoder_result) do
        double(
          latitude: 37.3318,
          longitude: -122.0312,
          city: "Cupertino",
          state_code: "CA",
          country_code: "US",
          postal_code: "95014",
          address: "1 Infinite Loop, Cupertino, CA 95014, USA"
        )
      end

      before do
        allow(Geocoder).to receive(:search).with(address).and_return([geocoder_result])
      end

      it 'returns location data with all required fields' do
        result = service.geocode

        expect(result).to include(
          latitude: 37.3318,
          longitude: -122.0312,
          city: "Cupertino",
          state: "CA",
          zip_code: "95014",
          country: "US",
          formatted_address: "1 Infinite Loop, Cupertino, CA 95014, USA"
        )
      end
    end

    context 'when no results are found' do
      before do
        allow(Geocoder).to receive(:search).with(address).and_return([])
      end

      it 'raises GeocodingError' do
        expect { service.geocode }.to raise_error(
          GeocodingService::GeocodingError,
          "Geocoding error: Unable to find location for the given address"
        )
      end
    end
  end
end