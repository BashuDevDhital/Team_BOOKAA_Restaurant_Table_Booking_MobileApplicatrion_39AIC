import 'package:flutter/material.dart';

/// Operational status of an order.
enum OrderStatus {
  newOrder,
  accepted,
  preparing,
  ready,
  served,
  completed,
  cancelled,
}

extension OrderStatusExtension on OrderStatus {
  String get label {
    switch (this) {
      case OrderStatus.newOrder:
        return 'New Order';
      case OrderStatus.accepted:
        return 'Accepted';
      case OrderStatus.preparing:
        return 'Preparing';
      case OrderStatus.ready:
        return 'Ready';
      case OrderStatus.served:
        return 'Served';
      case OrderStatus.completed:
        return 'Completed';
      case OrderStatus.cancelled:
        return 'Cancelled';
    }
  }

  Color get color {
    switch (this) {
      case OrderStatus.newOrder:
        return const Color(0xFFFF6B0F); // primary orange
      case OrderStatus.accepted:
        return const Color(0xFF2F6FDB); // blue
      case OrderStatus.preparing:
        return const Color(0xFFB54708); // amber
      case OrderStatus.ready:
        return const Color(0xFF2E9B5A); // green
      case OrderStatus.served:
        return const Color(0xFF0F8B8D); // teal
      case OrderStatus.completed:
        return const Color(0xFF7A756C); // gray
      case OrderStatus.cancelled:
        return const Color(0xFFD92D20); // red
    }
  }

  Color get tint {
    switch (this) {
      case OrderStatus.newOrder:
        return const Color(0xFFFFE3D6);
      case OrderStatus.accepted:
        return const Color(0xFFE3EDFF);
      case OrderStatus.preparing:
        return const Color(0xFFFEF0C7);
      case OrderStatus.ready:
        return const Color(0xFFE4EFE4);
      case OrderStatus.served:
        return const Color(0xFFE0F2F1);
      case OrderStatus.completed:
        return const Color(0xFFEDEDF0);
      case OrderStatus.cancelled:
        return const Color(0xFFFEE4E2);
    }
  }
}

/// Payment status of an order.
enum OrderPaymentStatus {
  pending,
  successful,
  failed,
  refunded,
  payAtRestaurant,
}

extension OrderPaymentStatusExtension on OrderPaymentStatus {
  String get label {
    switch (this) {
      case OrderPaymentStatus.pending:
        return 'Payment Pending';
      case OrderPaymentStatus.successful:
        return 'Paid';
      case OrderPaymentStatus.failed:
        return 'Payment Failed';
      case OrderPaymentStatus.refunded:
        return 'Refunded';
      case OrderPaymentStatus.payAtRestaurant:
        return 'Pay at Restaurant';
    }
  }

  Color get color {
    switch (this) {
      case OrderPaymentStatus.pending:
        return const Color(0xFFB54708); // amber
      case OrderPaymentStatus.successful:
        return const Color(0xFF2E9B5A); // green
      case OrderPaymentStatus.failed:
        return const Color(0xFFD92D20); // red
      case OrderPaymentStatus.refunded:
        return const Color(0xFF7A756C); // gray
      case OrderPaymentStatus.payAtRestaurant:
        return const Color(0xFFFF6B0F); // orange
    }
  }
}

/// Requested timing mode for serving food.
enum RequestedServingType {
  whenGuestsArrive,
  atTime,
  withStarters,
}

extension RequestedServingTypeExtension on RequestedServingType {
  String get label {
    switch (this) {
      case RequestedServingType.whenGuestsArrive:
        return 'When guests arrive';
      case RequestedServingType.atTime:
        return 'At specified time';
      case RequestedServingType.withStarters:
        return 'Serve with starters';
    }
  }
}

/// Single item within an order.
class OrderItem {
  final String name;
  final int quantity;
  final int unitPrice;
  final String? variant; // e.g. "Medium", "Large", "Jhol", "Steamed"
  final List<String> addOns;
  final String? specialInstructions;
  final bool isNowUnavailable;

  const OrderItem({
    required this.name,
    required this.quantity,
    required this.unitPrice,
    this.variant,
    this.addOns = const [],
    this.specialInstructions,
    this.isNowUnavailable = false,
  });

  int get totalPrice => unitPrice * quantity;

  OrderItem copyWith({
    String? name,
    int? quantity,
    int? unitPrice,
    String? variant,
    List<String>? addOns,
    String? specialInstructions,
    bool? isNowUnavailable,
  }) {
    return OrderItem(
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
      unitPrice: unitPrice ?? this.unitPrice,
      variant: variant ?? this.variant,
      addOns: addOns ?? this.addOns,
      specialInstructions: specialInstructions ?? this.specialInstructions,
      isNowUnavailable: isNowUnavailable ?? this.isNowUnavailable,
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'quantity': quantity,
        'unitPrice': unitPrice,
        'variant': variant,
        'addOns': addOns,
        'specialInstructions': specialInstructions,
        'isNowUnavailable': isNowUnavailable,
      };

  factory OrderItem.fromJson(Map<String, dynamic> json) => OrderItem(
        name: json['name'] as String,
        quantity: json['quantity'] as int,
        unitPrice: json['unitPrice'] as int,
        variant: json['variant'] as String?,
        addOns: List<String>.from(json['addOns'] ?? []),
        specialInstructions: json['specialInstructions'] as String?,
        isNowUnavailable: json['isNowUnavailable'] as bool? ?? false,
      );
}

/// Event timeline entry for order history.
class OrderEvent {
  final DateTime time;
  final String text;
  final String actor; // e.g. "Receptionist", "Kitchen Staff", "System"

  const OrderEvent({
    required this.time,
    required this.text,
    required this.actor,
  });

  Map<String, dynamic> toJson() => {
        'time': time.toIso8601String(),
        'text': text,
        'actor': actor,
      };

  factory OrderEvent.fromJson(Map<String, dynamic> json) => OrderEvent(
        time: DateTime.parse(json['time'] as String),
        text: json['text'] as String,
        actor: json['actor'] as String,
      );
}

/// Primary Order domain model.
class Order {
  final String id; // e.g. "OD-2041"
  final String bookingId; // e.g. "BK-1029"
  final String tableName; // e.g. "Table 3"
  final String customerName;
  final String customerPhone;
  final int guests;
  final List<OrderItem> items;
  final String? orderNote;
  final RequestedServingType requestedServingType;
  final String? requestedServingTimeStr; // e.g. "7:45 PM"
  final String? arrivalTime; // e.g. "7:30 PM"
  final OrderStatus status;
  final OrderPaymentStatus paymentStatus;
  final String paymentMethod; // eSewa, Khalti, Card, Cash
  final String? paymentReference;
  final DateTime createdAt;
  final DateTime? acceptedAt;
  final DateTime? preparingAt;
  final DateTime? readyAt;
  final DateTime? servedAt;
  final DateTime? completedAt;
  final String? cancelReason;
  final bool rejectedByRestaurant;
  final List<OrderEvent> history;

  const Order({
    required this.id,
    required this.bookingId,
    required this.tableName,
    required this.customerName,
    required this.customerPhone,
    required this.guests,
    required this.items,
    this.orderNote,
    this.requestedServingType = RequestedServingType.whenGuestsArrive,
    this.requestedServingTimeStr,
    this.arrivalTime,
    required this.status,
    required this.paymentStatus,
    required this.paymentMethod,
    this.paymentReference,
    required this.createdAt,
    this.acceptedAt,
    this.preparingAt,
    this.readyAt,
    this.servedAt,
    this.completedAt,
    this.cancelReason,
    this.rejectedByRestaurant = false,
    this.history = const [],
  });

  int get subtotal => items.fold(0, (sum, item) => sum + item.totalPrice);
  int get total => subtotal; // Extend for service charge / tax if needed
  int get itemCount => items.fold(0, (sum, item) => sum + item.quantity);

  bool get canAccept =>
      status == OrderStatus.newOrder &&
      (paymentStatus == OrderPaymentStatus.successful ||
          paymentStatus == OrderPaymentStatus.payAtRestaurant);

  bool get isActive =>
      status != OrderStatus.completed && status != OrderStatus.cancelled;

  Order copyWith({
    String? id,
    String? bookingId,
    String? tableName,
    String? customerName,
    String? customerPhone,
    int? guests,
    List<OrderItem>? items,
    String? orderNote,
    RequestedServingType? requestedServingType,
    String? requestedServingTimeStr,
    String? arrivalTime,
    OrderStatus? status,
    OrderPaymentStatus? paymentStatus,
    String? paymentMethod,
    String? paymentReference,
    DateTime? createdAt,
    DateTime? acceptedAt,
    DateTime? preparingAt,
    DateTime? readyAt,
    DateTime? servedAt,
    DateTime? completedAt,
    String? cancelReason,
    bool? rejectedByRestaurant,
    List<OrderEvent>? history,
  }) {
    return Order(
      id: id ?? this.id,
      bookingId: bookingId ?? this.bookingId,
      tableName: tableName ?? this.tableName,
      customerName: customerName ?? this.customerName,
      customerPhone: customerPhone ?? this.customerPhone,
      guests: guests ?? this.guests,
      items: items ?? this.items,
      orderNote: orderNote ?? this.orderNote,
      requestedServingType: requestedServingType ?? this.requestedServingType,
      requestedServingTimeStr:
          requestedServingTimeStr ?? this.requestedServingTimeStr,
      arrivalTime: arrivalTime ?? this.arrivalTime,
      status: status ?? this.status,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      paymentReference: paymentReference ?? this.paymentReference,
      createdAt: createdAt ?? this.createdAt,
      acceptedAt: acceptedAt ?? this.acceptedAt,
      preparingAt: preparingAt ?? this.preparingAt,
      readyAt: readyAt ?? this.readyAt,
      servedAt: servedAt ?? this.servedAt,
      completedAt: completedAt ?? this.completedAt,
      cancelReason: cancelReason ?? this.cancelReason,
      rejectedByRestaurant: rejectedByRestaurant ?? this.rejectedByRestaurant,
      history: history ?? this.history,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'bookingId': bookingId,
        'tableName': tableName,
        'customerName': customerName,
        'customerPhone': customerPhone,
        'guests': guests,
        'items': items.map((e) => e.toJson()).toList(),
        'orderNote': orderNote,
        'requestedServingType': requestedServingType.index,
        'requestedServingTimeStr': requestedServingTimeStr,
        'arrivalTime': arrivalTime,
        'status': status.index,
        'paymentStatus': paymentStatus.index,
        'paymentMethod': paymentMethod,
        'paymentReference': paymentReference,
        'createdAt': createdAt.toIso8601String(),
        'acceptedAt': acceptedAt?.toIso8601String(),
        'preparingAt': preparingAt?.toIso8601String(),
        'readyAt': readyAt?.toIso8601String(),
        'servedAt': servedAt?.toIso8601String(),
        'completedAt': completedAt?.toIso8601String(),
        'cancelReason': cancelReason,
        'rejectedByRestaurant': rejectedByRestaurant,
        'history': history.map((e) => e.toJson()).toList(),
      };

  factory Order.fromJson(Map<String, dynamic> json) => Order(
        id: json['id'] as String,
        bookingId: json['bookingId'] as String,
        tableName: json['tableName'] as String,
        customerName: json['customerName'] as String,
        customerPhone: json['customerPhone'] as String,
        guests: json['guests'] as int,
        items: (json['items'] as List)
            .map((e) => OrderItem.fromJson(e as Map<String, dynamic>))
            .toList(),
        orderNote: json['orderNote'] as String?,
        requestedServingType:
            RequestedServingType.values[json['requestedServingType'] as int],
        requestedServingTimeStr: json['requestedServingTimeStr'] as String?,
        arrivalTime: json['arrivalTime'] as String?,
        status: OrderStatus.values[json['status'] as int],
        paymentStatus:
            OrderPaymentStatus.values[json['paymentStatus'] as int],
        paymentMethod: json['paymentMethod'] as String,
        paymentReference: json['paymentReference'] as String?,
        createdAt: DateTime.parse(json['createdAt'] as String),
        acceptedAt: json['acceptedAt'] != null
            ? DateTime.parse(json['acceptedAt'] as String)
            : null,
        preparingAt: json['preparingAt'] != null
            ? DateTime.parse(json['preparingAt'] as String)
            : null,
        readyAt: json['readyAt'] != null
            ? DateTime.parse(json['readyAt'] as String)
            : null,
        servedAt: json['servedAt'] != null
            ? DateTime.parse(json['servedAt'] as String)
            : null,
        completedAt: json['completedAt'] != null
            ? DateTime.parse(json['completedAt'] as String)
            : null,
        cancelReason: json['cancelReason'] as String?,
        rejectedByRestaurant: json['rejectedByRestaurant'] as bool? ?? false,
        history: (json['history'] as List? ?? [])
            .map((e) => OrderEvent.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

/// Filter criteria for querying orders.
class OrderFilter {
  final String? query;
  final List<OrderStatus>? statuses;
  final String dateFilter; // 'today', 'tomorrow', 'all', 'specific'
  final DateTime? specificDate;
  final String? bookingId;

  const OrderFilter({
    this.query,
    this.statuses,
    this.dateFilter = 'today',
    this.specificDate,
    this.bookingId,
  });

  bool get isActive =>
      (query != null && query!.trim().isNotEmpty) ||
      (statuses != null && statuses!.isNotEmpty) ||
      dateFilter != 'today' ||
      (bookingId != null && bookingId!.trim().isNotEmpty);

  OrderFilter copyWith({
    String? query,
    List<OrderStatus>? statuses,
    String? dateFilter,
    DateTime? specificDate,
    String? bookingId,
  }) {
    return OrderFilter(
      query: query ?? this.query,
      statuses: statuses ?? this.statuses,
      dateFilter: dateFilter ?? this.dateFilter,
      specificDate: specificDate ?? this.specificDate,
      bookingId: bookingId ?? this.bookingId,
    );
  }
}
