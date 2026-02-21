class ProductModel {
  final String id;
  final String name;
  final String category;
  final double price;
  final String imageUrl;
  final String? description;
  final List<String> features;
  final List<String> colors;
  final bool isBestseller;

  const ProductModel({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.imageUrl,
    this.description,
    this.features = const [],
    this.colors = const [],
    this.isBestseller = false,
  });
}

// Hardcoded catalog from Chamelo.com scrape
final List<ProductModel> chameloCatalog = [
  const ProductModel(
    id: 'aura-black',
    name: 'Aura',
    category: 'Lifestyle',
    price: 385.00,
    imageUrl: 'assets/images/aura.png',
    description:
        'Designed for everyday use. Elegant, modern, and built for comfort with smart tint control.',
    features: ['Electrochromic lenses', 'UV400', 'Smart tint', '8h battery'],
    colors: ['Black', 'Tortoise'],
    isBestseller: true,
  ),
  const ProductModel(
    id: 'music-shield',
    name: 'Music Shield',
    category: 'Lifestyle',
    price: 260.00,
    imageUrl: 'assets/images/music_shield.png',
    description:
        'Music-enabled sunglasses with open-ear audio and smart lens tinting.',
    features: ['Bluetooth 5.3', 'Open-ear audio', 'Smart tint', '6h battery'],
    colors: ['Black'],
    isBestseller: true,
  ),
  const ProductModel(
    id: 'falcon',
    name: 'Falcon',
    category: 'Sport',
    price: 199.00,
    imageUrl: 'assets/images/falcon.png',
    description: 'Performance sport sunglasses with adaptive tinting lenses.',
    features: [
      'Lightweight frame',
      'Anti-slip grip',
      'Adaptive tint',
      'Sweat resistant',
    ],
    colors: ['Black', 'White'],
    isBestseller: true,
  ),
  const ProductModel(
    id: 'zurix',
    name: 'Zurix',
    category: 'Sport',
    price: 179.00,
    imageUrl: 'assets/images/falcon.png',
    description:
        'Versatile sport sunglasses suitable for any outdoor activity.',
    features: ['Wraparound design', 'UV400', 'Smart tint', 'Lightweight'],
    colors: ['Black'],
    isBestseller: false,
  ),
  const ProductModel(
    id: 'prismatic-midnight',
    name: 'Prismatic - Midnight',
    category: 'Prismatic',
    price: 199.00,
    imageUrl: 'assets/images/prismatic.png',
    description: 'Bold prismatic lenses with iridescent finish.',
    features: ['Prismatic lenses', 'UV400', 'Smart tint', 'Fashion-forward'],
    colors: ['Midnight'],
    isBestseller: false,
  ),
  const ProductModel(
    id: 'prismatic-sunset',
    name: 'Prismatic - Sunset',
    category: 'Prismatic',
    price: 199.00,
    imageUrl: 'assets/images/prismatic.png',
    description: 'Warm prismatic tones with smart lens technology.',
    features: ['Prismatic lenses', 'UV400', 'Smart tint', 'Fashion-forward'],
    colors: ['Sunset'],
    isBestseller: false,
  ),
  const ProductModel(
    id: 'navigator',
    name: 'Navigator',
    category: 'Lifestyle',
    price: 199.00,
    imageUrl: 'assets/images/aura.png',
    description: 'Classic navigator silhouette with smart tinting technology.',
    features: ['Navigator shape', 'UV400', 'Smart tint', 'Timeless design'],
    colors: ['Gold', 'Silver'],
    isBestseller: false,
  ),
  const ProductModel(
    id: 'visor-alpha',
    name: 'Visor Alpha',
    category: 'Sport',
    price: 199.00,
    imageUrl: 'assets/images/falcon.png',
    description: 'Sport visor with full-coverage smart tinting lens.',
    features: ['Full visor lens', 'UV400', 'Ventilation', 'Sport grip'],
    colors: ['Black'],
    isBestseller: false,
  ),
];

final List<String> productCategories = [
  'All',
  'Sport',
  'Lifestyle',
  'Prismatic',
  'Accessories',
];
