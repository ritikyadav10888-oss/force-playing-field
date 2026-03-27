import 'package:equatable/equatable.dart';

enum BookingStatus { pending, confirmed, completed, cancelled }

class SlotModel extends Equatable {
  final String id;
  final String turfId;
  final DateTime date;
  final String startTime;
  final String endTime;
  final double price;
  final bool isAvailable;
  final bool isSelected;

  const SlotModel({
    required this.id,
    required this.turfId,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.price,
    this.isAvailable = true,
    this.isSelected = false,
  });

  factory SlotModel.fromJson(Map<String, dynamic> json) => SlotModel(
        id: json['id'] as String,
        turfId: json['turf_id'] as String,
        date: DateTime.parse(json['date'] as String),
        startTime: json['start_time'] as String,
        endTime: json['end_time'] as String,
        price: (json['price'] as num).toDouble(),
        isAvailable: json['is_available'] as bool? ?? true,
      );

  SlotModel copyWith({bool? isSelected, bool? isAvailable}) => SlotModel(
        id: id,
        turfId: turfId,
        date: date,
        startTime: startTime,
        endTime: endTime,
        price: price,
        isAvailable: isAvailable ?? this.isAvailable,
        isSelected: isSelected ?? this.isSelected,
      );

  @override
  List<Object?> get props => [id, isAvailable, isSelected];
}

class BookingModel extends Equatable {
  final String id;
  final String userId;
  final String turfId;
  final String turfName;
  final String turfImage;
  final String turfAddress;
  final DateTime date;
  final String startTime;
  final String endTime;
  final List<String> sports;
  final double totalAmount;
  final BookingStatus status;
  final String? cancellationReason;
  final String? paymentId;
  final String paymentMethod;
  final String qrCode;
  final DateTime createdAt;

  const BookingModel({
    required this.id,
    required this.userId,
    required this.turfId,
    required this.turfName,
    required this.turfImage,
    required this.turfAddress,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.sports,
    required this.totalAmount,
    required this.status,
    this.cancellationReason,
    this.paymentId,
    required this.paymentMethod,
    required this.qrCode,
    required this.createdAt,
  });

  factory BookingModel.fromJson(Map<String, dynamic> json) => BookingModel(
        id: json['id'] as String,
        userId: json['user_id'] as String,
        turfId: json['turf_id'] as String,
        turfName: json['turf_name'] as String,
        turfImage: json['turf_image'] as String? ?? '',
        turfAddress: json['turf_address'] as String? ?? '',
        date: DateTime.parse(json['date'] as String),
        startTime: json['start_time'] as String,
        endTime: json['end_time'] as String,
        sports: (json['sports'] as List<dynamic>?)?.map((e) => e as String).toList() ?? [],
        totalAmount: (json['total_amount'] as num).toDouble(),
        status: BookingStatus.values.firstWhere(
          (e) => e.name == json['status'],
          orElse: () => BookingStatus.pending,
        ),
        cancellationReason: json['cancellation_reason'] as String?,
        paymentId: json['payment_id'] as String?,
        paymentMethod: json['payment_method'] as String? ?? 'online',
        qrCode: json['qr_code'] as String? ?? '',
        createdAt: DateTime.parse(json['created_at'] as String),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'user_id': userId,
        'turf_id': turfId,
        'turf_name': turfName,
        'turf_image': turfImage,
        'turf_address': turfAddress,
        'date': date.toIso8601String(),
        'start_time': startTime,
        'end_time': endTime,
        'sports': sports,
        'total_amount': totalAmount,
        'status': status.name,
        'cancellation_reason': cancellationReason,
        'payment_id': paymentId,
        'payment_method': paymentMethod,
        'qr_code': qrCode,
        'created_at': createdAt.toIso8601String(),
      };

  bool get isUpcoming =>
      status == BookingStatus.confirmed &&
      date.isAfter(DateTime.now().subtract(const Duration(hours: 1)));

  bool get isPast =>
      status == BookingStatus.completed ||
      (status == BookingStatus.confirmed && date.isBefore(DateTime.now()));

  bool get isCancellable =>
      status == BookingStatus.pending || status == BookingStatus.confirmed;

  @override
  List<Object?> get props => [id, status, totalAmount];
}
