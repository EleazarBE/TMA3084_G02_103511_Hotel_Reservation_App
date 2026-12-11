import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geolocator_platform_interface/geolocator_platform_interface.dart';
import 'package:mocktail/mocktail.dart';
import 'package:hotel_reservation_app/location_service.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class MockGeolocatorPlatform extends Mock
    with MockPlatformInterfaceMixin
    implements GeolocatorPlatform {}

void main() {
  late MockGeolocatorPlatform mockGeolocator;
  late GeolocatorPlatform originalPlatform;
  late LocationService locationService;

  setUp(() {
    originalPlatform = GeolocatorPlatform.instance;
    mockGeolocator = MockGeolocatorPlatform();
    GeolocatorPlatform.instance = mockGeolocator;
    locationService = LocationService();
  });

  tearDown(() {
    GeolocatorPlatform.instance = originalPlatform;
  });

  group('LocationService tests', () {
    test('throws exception when location services are disabled', () async {
      when(() => mockGeolocator.isLocationServiceEnabled())
          .thenAnswer((_) async => false);

      expect(
        () => locationService.getCurrentLocation(),
        throwsA(
          isA<Exception>().having(
            (error) => error.toString(),
            'message',
            contains('Location services are disabled.'),
          ),
        ),
      );
    });

    test('throws exception when permission remains denied', () async {
      when(() => mockGeolocator.isLocationServiceEnabled())
          .thenAnswer((_) async => true);

      when(() => mockGeolocator.checkPermission())
          .thenAnswer((_) async => LocationPermission.denied);

      when(() => mockGeolocator.requestPermission())
          .thenAnswer((_) async => LocationPermission.denied);

      expect(
        () => locationService.getCurrentLocation(),
        throwsA(
          isA<Exception>().having(
            (error) => error.toString(),
            'message',
            contains('Location permission was denied.'),
          ),
        ),
      );
    });

    test('throws exception when permission is permanently denied', () async {
      when(() => mockGeolocator.isLocationServiceEnabled())
          .thenAnswer((_) async => true);

      when(() => mockGeolocator.checkPermission())
          .thenAnswer((_) async => LocationPermission.deniedForever);

      expect(
        () => locationService.getCurrentLocation(),
        throwsA(
          isA<Exception>().having(
            (error) => error.toString(),
            'message',
            contains('permanently denied'),
          ),
        ),
      );
    });
  });
}
