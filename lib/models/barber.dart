class ServiceItem {
  const ServiceItem({
    required this.id,
    required this.title,
    required this.priceUzs,
    required this.durationMinutes,
  });

  final int id;
  final String title;
  final int priceUzs;
  final int durationMinutes;

  factory ServiceItem.fromJson(Map<String, dynamic> json) {
    return ServiceItem(
      id: (json['id'] as num).toInt(),
      title: json['title'] as String,
      priceUzs: (json['priceUzs'] as num).toInt(),
      durationMinutes: (json['durationMinutes'] as num).toInt(),
    );
  }
}

class BarberSummary {
  const BarberSummary({
    required this.id,
    required this.name,
    required this.salonName,
    required this.district,
    required this.address,
    required this.rating,
    required this.reviewsCount,
    required this.imageUrl,
    required this.experienceYears,
    required this.startingPrice,
    required this.availableServices,
  });

  final int id;
  final String name;
  final String salonName;
  final String district;
  final String address;
  final double rating;
  final int reviewsCount;
  final String? imageUrl;
  final int experienceYears;
  final int? startingPrice;
  final List<int> availableServices;

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    if (parts.isNotEmpty && parts[0].isNotEmpty) {
      return parts[0][0].toUpperCase();
    }
    return '?';
  }

  factory BarberSummary.fromJson(Map<String, dynamic> json) {
    final rawServices = (json['availableServices'] as List?) ?? const [];
    return BarberSummary(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      salonName: json['salonName'] as String,
      district: json['district'] as String,
      address: json['address'] as String,
      rating: (json['rating'] as num).toDouble(),
      reviewsCount: (json['reviewsCount'] as num).toInt(),
      imageUrl: json['imageUrl'] as String?,
      experienceYears: (json['experienceYears'] as num).toInt(),
      startingPrice: (json['startingPrice'] as num?)?.toInt(),
      availableServices: rawServices.map((e) => (e as num).toInt()).toList(),
    );
  }
}

class BarberDetail {
  const BarberDetail({
    required this.id,
    required this.name,
    required this.salonName,
    required this.district,
    required this.address,
    required this.phone,
    required this.bio,
    required this.rating,
    required this.reviewsCount,
    required this.imageUrl,
    required this.experienceYears,
    required this.workStart,
    required this.workEnd,
    required this.startingPrice,
    required this.services,
  });

  final int id;
  final String name;
  final String salonName;
  final String district;
  final String address;
  final String? phone;
  final String? bio;
  final double rating;
  final int reviewsCount;
  final String? imageUrl;
  final int experienceYears;
  final String workStart;
  final String workEnd;
  final int? startingPrice;
  final List<ServiceItem> services;

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    if (parts.isNotEmpty && parts[0].isNotEmpty) {
      return parts[0][0].toUpperCase();
    }
    return '?';
  }

  factory BarberDetail.fromJson(Map<String, dynamic> json) {
    final rawServices = (json['services'] as List?) ?? const [];
    return BarberDetail(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      salonName: json['salonName'] as String,
      district: json['district'] as String,
      address: json['address'] as String,
      phone: json['phone'] as String?,
      bio: json['bio'] as String?,
      rating: (json['rating'] as num).toDouble(),
      reviewsCount: (json['reviewsCount'] as num).toInt(),
      imageUrl: json['imageUrl'] as String?,
      experienceYears: (json['experienceYears'] as num).toInt(),
      workStart: json['workStart'] as String,
      workEnd: json['workEnd'] as String,
      startingPrice: (json['startingPrice'] as num?)?.toInt(),
      services: rawServices
          .map((e) => ServiceItem.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
