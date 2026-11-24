import 'barber.dart';

class BookingBarber {
  const BookingBarber({
    required this.id,
    required this.name,
    required this.salonName,
    required this.district,
    required this.address,
    required this.phone,
    required this.imageUrl,
    required this.rating,
  });

  final int id;
  final String name;
  final String salonName;
  final String district;
  final String address;
  final String? phone;
  final String? imageUrl;
  final double rating;

  factory BookingBarber.fromJson(Map<String, dynamic> json) {
    return BookingBarber(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      salonName: json['salonName'] as String,
      district: json['district'] as String,
      address: json['address'] as String,
      phone: json['phone'] as String?,
      imageUrl: json['imageUrl'] as String?,
      rating: (json['rating'] as num).toDouble(),
    );
  }
}

enum BookingStatus { confirmed, completed, cancelled, unknown }

class Booking {
  const Booking({
    required this.bookingId,
    required this.barber,
    required this.services,
    required this.appointmentDate,
    required this.slotTime,
    required this.endTime,
    required this.clientName,
    required this.clientPhone,
    required this.notes,
    required this.totalPrice,
    required this.totalDuration,
    required this.status,
    required this.canCancel,
    required this.canReview,
    required this.createdAt,
  });

  final int bookingId;
  final BookingBarber barber;
  final List<ServiceItem> services;
  final DateTime appointmentDate;
  final String slotTime;
  final String endTime;
  final String clientName;
  final String clientPhone;
  final String? notes;
  final int totalPrice;
  final int totalDuration;
  final BookingStatus status;
  final bool canCancel;
  final bool canReview;
  final DateTime createdAt;

  factory Booking.fromJson(Map<String, dynamic> json) {
    final rawStatus = json['status'] as String?;
    BookingStatus parsedStatus = BookingStatus.unknown;
    if (rawStatus == 'confirmed') {
      parsedStatus = BookingStatus.confirmed;
    } else if (rawStatus == 'completed') {
      parsedStatus = BookingStatus.completed;
    } else if (rawStatus == 'cancelled') {
      parsedStatus = BookingStatus.cancelled;
    }
    final rawServices = (json['services'] as List?) ?? const [];

    return Booking(
      bookingId: (json['bookingId'] as num).toInt(),
      barber: BookingBarber.fromJson(json['barber'] as Map<String, dynamic>),
      services: rawServices
          .map((e) => ServiceItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      appointmentDate: DateTime.parse(json['appointmentDate'] as String),
      slotTime: json['slotTime'] as String,
      endTime: json['endTime'] as String,
      clientName: json['clientName'] as String,
      clientPhone: json['clientPhone'] as String,
      notes: json['notes'] as String?,
      totalPrice: (json['totalPrice'] as num).toInt(),
      totalDuration: (json['totalDuration'] as num).toInt(),
      status: parsedStatus,
      canCancel: json['canCancel'] as bool,
      canReview: json['canReview'] as bool,
      createdAt: DateTime.parse(json['createdAt'] as String).toLocal(),
    );
  }
}

class BookingDraft {
  const BookingDraft({
    required this.barber,
    required this.services,
    this.date,
    this.slotTime,
  });

  final BarberDetail barber;
  final List<ServiceItem> services;
  final DateTime? date;
  final String? slotTime;

  int get totalPrice {
    var sum = 0;
    for (final s in services) {
      sum += s.priceUzs;
    }
    return sum;
  }

  int get totalDuration {
    var sum = 0;
    for (final s in services) {
      sum += s.durationMinutes;
    }
    return sum;
  }

  BookingDraft copyWith({
    DateTime? date,
    String? slotTime,
  }) {
    return BookingDraft(
      barber: barber,
      services: services,
      date: date ?? this.date,
      slotTime: slotTime ?? this.slotTime,
    );
  }
}
