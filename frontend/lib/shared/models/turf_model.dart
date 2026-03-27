import 'package:equatable/equatable.dart';

class AmenityModel {
  final String name;
  final String icon;

  const AmenityModel({required this.name, required this.icon});

  factory AmenityModel.fromJson(Map<String, dynamic> json) => AmenityModel(
        name: json['name'] as String,
        icon: json['icon'] as String? ?? '✓',
      );

  Map<String, dynamic> toJson() => {'name': name, 'icon': icon};
}

class ReviewModel {
  final String id;
  final String userId;
  final String userName;
  final String? userAvatar;
  final double rating;
  final String comment;
  final DateTime createdAt;

  const ReviewModel({
    required this.id,
    required this.userId,
    required this.userName,
    this.userAvatar,
    required this.rating,
    required this.comment,
    required this.createdAt,
  });

  factory ReviewModel.fromJson(Map<String, dynamic> json) => ReviewModel(
        id: json['id'] as String,
        userId: json['user_id'] as String,
        userName: json['user_name'] as String,
        userAvatar: json['user_avatar'] as String?,
        rating: (json['rating'] as num).toDouble(),
        comment: json['comment'] as String,
        createdAt: DateTime.parse(json['created_at'] as String),
      );
}

class TurfModel extends Equatable {
  final String id;
  final String name;
  final String description;
  final String address;
  final String city;
  final double latitude;
  final double longitude;
  final List<String> sports;
  final List<String> images;
  final List<AmenityModel> amenities;
  final double pricePerHour;
  final double? discountedPrice;
  final double rating;
  final int reviewCount;
  final List<ReviewModel> reviews;
  final String openTime;
  final String closeTime;
  final bool isAvailable;
  final bool isFeatured;
  final bool isFavorite;
  final String ownerId;
  final Map<String, dynamic> rules;

  const TurfModel({
    required this.id,
    required this.name,
    required this.description,
    required this.address,
    required this.city,
    required this.latitude,
    required this.longitude,
    required this.sports,
    required this.images,
    required this.amenities,
    required this.pricePerHour,
    this.discountedPrice,
    required this.rating,
    required this.reviewCount,
    this.reviews = const [],
    required this.openTime,
    required this.closeTime,
    this.isAvailable = true,
    this.isFeatured = false,
    this.isFavorite = false,
    required this.ownerId,
    this.rules = const {},
  });

  factory TurfModel.fromJson(Map<String, dynamic> json) => TurfModel(
        id: json['id'] as String,
        name: json['name'] as String,
        description: json['description'] as String? ?? '',
        address: json['address'] as String,
        city: json['city'] as String,
        latitude: (json['latitude'] as num?)?.toDouble() ?? 0.0,
        longitude: (json['longitude'] as num?)?.toDouble() ?? 0.0,
        sports: (json['sports'] as List<dynamic>?)?.map((e) => e as String).toList() ?? [],
        images: (json['images'] as List<dynamic>?)?.map((e) => e as String).toList() ?? [],
        amenities: (json['amenities'] as List<dynamic>?)
                ?.map((e) => AmenityModel.fromJson(e as Map<String, dynamic>))
                .toList() ??
            [],
        pricePerHour: (json['price_per_hour'] as num).toDouble(),
        discountedPrice: (json['discounted_price'] as num?)?.toDouble(),
        rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
        reviewCount: json['review_count'] as int? ?? 0,
        reviews: (json['reviews'] as List<dynamic>?)
                ?.map((e) => ReviewModel.fromJson(e as Map<String, dynamic>))
                .toList() ??
            [],
        openTime: json['open_time'] as String? ?? '06:00',
        closeTime: json['close_time'] as String? ?? '23:00',
        isAvailable: json['is_available'] as bool? ?? true,
        isFeatured: json['is_featured'] as bool? ?? false,
        isFavorite: json['is_favorite'] as bool? ?? false,
        ownerId: json['owner_id'] as String,
        rules: json['rules'] as Map<String, dynamic>? ?? {},
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'address': address,
        'city': city,
        'latitude': latitude,
        'longitude': longitude,
        'sports': sports,
        'images': images,
        'amenities': amenities.map((a) => a.toJson()).toList(),
        'price_per_hour': pricePerHour,
        'discounted_price': discountedPrice,
        'rating': rating,
        'review_count': reviewCount,
        'open_time': openTime,
        'close_time': closeTime,
        'is_available': isAvailable,
        'is_featured': isFeatured,
        'is_favorite': isFavorite,
        'owner_id': ownerId,
        'rules': rules,
      };

  double get effectivePrice => discountedPrice ?? pricePerHour;
  bool get hasDiscount => discountedPrice != null && discountedPrice! < pricePerHour;
  String get primaryImage => images.isNotEmpty ? images.first : '';

  TurfModel copyWith({bool? isFavorite}) =>
      TurfModel(
        id: id,
        name: name,
        description: description,
        address: address,
        city: city,
        latitude: latitude,
        longitude: longitude,
        sports: sports,
        images: images,
        amenities: amenities,
        pricePerHour: pricePerHour,
        discountedPrice: discountedPrice,
        rating: rating,
        reviewCount: reviewCount,
        reviews: reviews,
        openTime: openTime,
        closeTime: closeTime,
        isAvailable: isAvailable,
        isFeatured: isFeatured,
        isFavorite: isFavorite ?? this.isFavorite,
        ownerId: ownerId,
        rules: rules,
      );

  @override
  List<Object?> get props => [id, name, isFavorite, rating];
}
