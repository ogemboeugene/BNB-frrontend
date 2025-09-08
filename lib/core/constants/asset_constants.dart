/// Asset constants for images, icons, and other assets
class AssetConstants {
  // App Icons
  static const String appIcon = 'assets/icons/willinghost.ico';
  static const String appLogo = 'assets/images/image.png';

  // Sample Property Images
  static const String bedroomImage = 'assets/images/bedroom.jpeg';
  static const String diningImage = 'assets/images/dinning.png';
  static const String kitchenImage = 'assets/images/kitchen.png';
  static const String kileleshwaProperty = 'assets/images/kileleshwa.jpeg';
  static const String kilimaniProperty = 'assets/images/kilimani.jpeg';

  // Sample featured properties with their images
  static const List<Map<String, String>> sampleProperties = [
    {
      'id': '1',
      'name': 'Luxury Apartment Kileleshwa',
      'location': 'Kileleshwa, Nairobi',
      'image': kileleshwaProperty,
      'price': 'KES 45,000',
      'type': 'Apartment',
    },
    {
      'id': '2',
      'name': 'Modern Villa Kilimani',
      'location': 'Kilimani, Nairobi',
      'image': kilimaniProperty,
      'price': 'KES 65,000',
      'type': 'Villa',
    },
    {
      'id': '3',
      'name': 'Cozy Studio with Kitchen',
      'location': 'Westlands, Nairobi',
      'image': kitchenImage,
      'price': 'KES 25,000',
      'type': 'Studio',
    },
    {
      'id': '4',
      'name': 'Executive Suite',
      'location': 'Upper Hill, Nairobi',
      'image': bedroomImage,
      'price': 'KES 55,000',
      'type': 'Suite',
    },
    {
      'id': '5',
      'name': 'Family Dining Space',
      'location': 'Karen, Nairobi',
      'image': diningImage,
      'price': 'KES 75,000',
      'type': 'House',
    },
  ];

  // Property room types with their images
  static const Map<String, String> roomImages = {
    'bedroom': bedroomImage,
    'kitchen': kitchenImage,
    'dining': diningImage,
  };

  // Default placeholder image
  static const String placeholderImage = appLogo;
}