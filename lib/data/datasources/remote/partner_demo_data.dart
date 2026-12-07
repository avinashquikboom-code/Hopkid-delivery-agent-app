import '../../../domain/entities/delivery_entities.dart';

/// Isolated fallback dataset used ONLY when API_BASE_URL is not configured.
class PartnerDemoData {
  PartnerDemoData._();

  static const DeliveryPartner partner = DeliveryPartner(
    id: 'DP-1042',
    name: 'Arjun Deshmukh',
    mobile: '+91 98765 11223',
    email: 'arjun.d@hopkid.in',
    city: 'Pune',
    vehicleNumber: 'MH 12 HP 4821',
    isVerified: true,
    isOnline: true,
  );

  static final List<DeliveryOrder> orders = [
    const DeliveryOrder(
      id: '#HPK2489',
      status: DeliveryOrderStatus.newOrder,
      distanceKm: 3.4,
      etaMinutes: 14,
      acceptCountdownSeconds: 45,
      estimatedEarnings: 65,
      pickupName: 'Hopkid Hub — Baner',
      pickupAddress: 'Shop 12, High Street Plaza, Baner Road, Pune - 411045',
      pickupPhone: '+91 98220 00111',
      customerName: 'Priya Sharma',
      customerAddress: 'Flat 402, Blossom Heights, Balewadi, Pune - 411045',
      customerPhone: '+91 98765 43210',
      customerLat: 18.5793,
      customerLng: 73.7694,
      deliveryOtp: '4821',
      createdAt: 'Just now',
      items: [
        OrderProductItem(
          id: 'p1',
          name: 'Dino Print T-Shirt (Boys)',
          size: '3–4 Y',
          quantity: 2,
          imageAsset: 'assets/images/dino_tshirt.jpg',
        ),
        OrderProductItem(
          id: 'p2',
          name: 'Hoodie Sweatshirt (Teal)',
          size: '5–6 Y',
          quantity: 1,
          imageAsset: 'assets/images/purple_hoodie.jpg',
        ),
      ],
    ),
    const DeliveryOrder(
      id: '#HPK2473',
      status: DeliveryOrderStatus.accepted,
      distanceKm: 2.1,
      etaMinutes: 9,
      acceptCountdownSeconds: 0,
      estimatedEarnings: 55,
      pickupName: 'Hopkid Hub — Aundh',
      pickupAddress: 'Unit 4, Parihar Chowk, Aundh, Pune - 411007',
      pickupPhone: '+91 98220 00222',
      customerName: 'Neha Patel',
      customerAddress: '14, Rose Villa, Wakad Road, Pune - 411057',
      customerPhone: '+91 98111 22334',
      customerLat: 18.5912,
      customerLng: 73.7611,
      deliveryOtp: '1234',
      createdAt: '18 mins ago',
      items: [
        OrderProductItem(
          id: 'p3',
          name: 'Girls Frill Party Dress',
          size: '3–4 Y',
          quantity: 1,
          imageAsset: 'assets/images/frill_dress.jpg',
        ),
      ],
    ),
    const DeliveryOrder(
      id: '#HPK2461',
      status: DeliveryOrderStatus.delivered,
      distanceKm: 4.0,
      etaMinutes: 16,
      acceptCountdownSeconds: 0,
      estimatedEarnings: 70,
      pickupName: 'Hopkid Hub — Baner',
      pickupAddress: 'Shop 12, High Street Plaza, Baner Road, Pune - 411045',
      pickupPhone: '+91 98220 00111',
      customerName: 'Rohan Mehta',
      customerAddress: 'B-203, Emerald Park, Kothrud, Pune - 411038',
      customerPhone: '+91 98230 55441',
      customerLat: 18.5074,
      customerLng: 73.8077,
      deliveryOtp: '5510',
      createdAt: 'Today, 10:15 AM',
      items: [
        OrderProductItem(
          id: 'p1',
          name: 'Dino Print T-Shirt (Boys)',
          size: '5–6 Y',
          quantity: 1,
          imageAsset: 'assets/images/dino_tshirt.jpg',
        ),
      ],
    ),
  ];

  static const EarningsSummary earnings = EarningsSummary(
    totalEarnings: 48650,
    thisMonth: 18420,
    today: 685,
    thisWeek: 4320,
    fixedSalary: 12000,
    deliveryIncentive: 4920,
    otherBonuses: 1500,
    payouts: [
      PayoutTransaction(
        id: 'PAY-9012',
        date: 'Dec 01, 2026',
        amount: 16840,
        status: 'Paid',
        method: 'Bank Transfer •••• 4821',
      ),
      PayoutTransaction(
        id: 'PAY-8841',
        date: 'Nov 15, 2026',
        amount: 14200,
        status: 'Paid',
        method: 'Bank Transfer •••• 4821',
      ),
      PayoutTransaction(
        id: 'PAY-8710',
        date: 'Nov 01, 2026',
        amount: 17610,
        status: 'Processing',
        method: 'Bank Transfer •••• 4821',
      ),
    ],
  );

  static const List<PartnerDocument> documents = [
    PartnerDocument(
      id: 'doc-1',
      title: 'Aadhaar Card',
      status: 'Verified',
      fileName: 'aadhaar_front_back.pdf',
    ),
    PartnerDocument(
      id: 'doc-2',
      title: 'Driving License',
      status: 'Verified',
      fileName: 'dl_mh12_arjun.jpg',
    ),
    PartnerDocument(
      id: 'doc-3',
      title: 'Vehicle RC & Insurance',
      status: 'Pending',
      fileName: 'rc_mh12hp4821.jpg',
    ),
  ];

  static const BankAccount bankAccount = BankAccount(
    accountHolder: 'Arjun Deshmukh',
    bankName: 'HDFC Bank',
    accountNumber: '50100234914821',
    ifscCode: 'HDFC0001234',
  );

  static const List<AttendanceRecord> attendance = [
    AttendanceRecord(
      date: 'Dec 07, 2026',
      checkIn: '09:05 AM',
      checkOut: '--',
      workingHours: 'Active',
      status: 'Present',
    ),
    AttendanceRecord(
      date: 'Dec 06, 2026',
      checkIn: '09:00 AM',
      checkOut: '06:30 PM',
      workingHours: '9h 30m',
      status: 'Present',
    ),
    AttendanceRecord(
      date: 'Dec 05, 2026',
      checkIn: '09:12 AM',
      checkOut: '06:15 PM',
      workingHours: '9h 03m',
      status: 'Present',
    ),
  ];

  static const List<PartnerNotification> notifications = [
    PartnerNotification(
      id: 'n1',
      title: 'New Order Assigned #HPK2489',
      body: 'Pickup from Hopkid Hub — Baner • Est. earnings ₹65',
      time: '2 mins ago',
      type: 'order',
    ),
    PartnerNotification(
      id: 'n2',
      title: 'Weekly Incentive Credited',
      body: '₹1,500 Festive Bonus added to your earnings wallet.',
      time: '3 hours ago',
      type: 'earnings',
    ),
    PartnerNotification(
      id: 'n3',
      title: 'Order #HPK2461 Delivered',
      body: 'Customer verified OTP delivery successfully.',
      time: 'Today, 10:42 AM',
      type: 'status',
      isRead: true,
    ),
  ];
}
