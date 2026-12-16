bool validCoordinates(double latitude, double longitude) =>
    latitude.isFinite &&
    latitude.abs() <= 90 &&
    longitude.isFinite &&
    longitude.abs() <= 180;

final class PickupLocation {
  const PickupLocation({
    required this.latitude,
    required this.longitude,
    required this.name,
  });

  final double latitude;
  final double longitude;
  final String name;
}
