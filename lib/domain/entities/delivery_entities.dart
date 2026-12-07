enum DeliveryOrderStatus {
  newOrder,
  accepted,
  pickedUp,
  outForDelivery,
  delivered,
  rejected,
}

class DeliveryPartner {
  final String id;
  final String name;
  final String mobile;
  final String email;
  final String city;
  final String vehicleNumber;
  final bool isVerified;
  final bool isOnline;

  const DeliveryPartner({
    required this.id,
    required this.name,
    required this.mobile,
    required this.email,
    required this.city,
    required this.vehicleNumber,
    required this.isVerified,
    required this.isOnline,
  });

  DeliveryPartner copyWith({
    String? name,
    String? email,
    String? city,
    String? vehicleNumber,
    bool? isOnline,
  }) {
    return DeliveryPartner(
      id: id,
      name: name ?? this.name,
      mobile: mobile,
      email: email ?? this.email,
      city: city ?? this.city,
      vehicleNumber: vehicleNumber ?? this.vehicleNumber,
      isVerified: isVerified,
      isOnline: isOnline ?? this.isOnline,
    );
  }
}

class OrderProductItem {
  final String id;
  final String name;
  final String size;
  final int quantity;
  final String imageAsset;

  const OrderProductItem({
    required this.id,
    required this.name,
    required this.size,
    required this.quantity,
    required this.imageAsset,
  });
}

class DeliveryOrder {
  final String id;
  final DeliveryOrderStatus status;
  final double distanceKm;
  final int etaMinutes;
  final int acceptCountdownSeconds;
  final double estimatedEarnings;
  final String pickupName;
  final String pickupAddress;
  final String pickupPhone;
  final String customerName;
  final String customerAddress;
  final String customerPhone;
  final double customerLat;
  final double customerLng;
  final List<OrderProductItem> items;
  final String deliveryOtp;
  final String createdAt;

  const DeliveryOrder({
    required this.id,
    required this.status,
    required this.distanceKm,
    required this.etaMinutes,
    required this.acceptCountdownSeconds,
    required this.estimatedEarnings,
    required this.pickupName,
    required this.pickupAddress,
    required this.pickupPhone,
    required this.customerName,
    required this.customerAddress,
    required this.customerPhone,
    required this.customerLat,
    required this.customerLng,
    required this.items,
    required this.deliveryOtp,
    required this.createdAt,
  });

  DeliveryOrder copyWith({DeliveryOrderStatus? status}) {
    return DeliveryOrder(
      id: id,
      status: status ?? this.status,
      distanceKm: distanceKm,
      etaMinutes: etaMinutes,
      acceptCountdownSeconds: acceptCountdownSeconds,
      estimatedEarnings: estimatedEarnings,
      pickupName: pickupName,
      pickupAddress: pickupAddress,
      pickupPhone: pickupPhone,
      customerName: customerName,
      customerAddress: customerAddress,
      customerPhone: customerPhone,
      customerLat: customerLat,
      customerLng: customerLng,
      items: items,
      deliveryOtp: deliveryOtp,
      createdAt: createdAt,
    );
  }
}

class DashboardOverview {
  final int totalOrdersToday;
  final double todaysEarnings;
  final int deliveredOrdersToday;
  final DeliveryOrder? incomingOrder;

  const DashboardOverview({
    required this.totalOrdersToday,
    required this.todaysEarnings,
    required this.deliveredOrdersToday,
    this.incomingOrder,
  });
}

class PayoutTransaction {
  final String id;
  final String date;
  final double amount;
  final String status;
  final String method;

  const PayoutTransaction({
    required this.id,
    required this.date,
    required this.amount,
    required this.status,
    required this.method,
  });
}

class EarningsSummary {
  final double totalEarnings;
  final double thisMonth;
  final double today;
  final double thisWeek;
  final double fixedSalary;
  final double deliveryIncentive;
  final double otherBonuses;
  final List<PayoutTransaction> payouts;

  const EarningsSummary({
    required this.totalEarnings,
    required this.thisMonth,
    required this.today,
    required this.thisWeek,
    required this.fixedSalary,
    required this.deliveryIncentive,
    required this.otherBonuses,
    required this.payouts,
  });
}

class PartnerDocument {
  final String id;
  final String title;
  final String status; // Verified, Pending, Rejected
  final String? fileName;

  const PartnerDocument({
    required this.id,
    required this.title,
    required this.status,
    this.fileName,
  });
}

class BankAccount {
  final String accountHolder;
  final String bankName;
  final String accountNumber;
  final String ifscCode;

  const BankAccount({
    required this.accountHolder,
    required this.bankName,
    required this.accountNumber,
    required this.ifscCode,
  });
}

class AttendanceRecord {
  final String date;
  final String checkIn;
  final String checkOut;
  final String workingHours;
  final String status;

  const AttendanceRecord({
    required this.date,
    required this.checkIn,
    required this.checkOut,
    required this.workingHours,
    required this.status,
  });
}

class PartnerNotification {
  final String id;
  final String title;
  final String body;
  final String time;
  final String type; // order, earnings, status
  final bool isRead;

  const PartnerNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.time,
    required this.type,
    this.isRead = false,
  });
}
