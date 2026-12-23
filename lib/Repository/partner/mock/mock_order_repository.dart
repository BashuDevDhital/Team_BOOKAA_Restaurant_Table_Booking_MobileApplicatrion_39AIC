// ignore_for_file: prefer_initializing_formals
import 'dart:async';
import '../../../model/partner/pre_order.dart';
import '../../../model/partner/table_overview.dart';
import '../order_repository.dart';
import '../table_repository.dart';

// TODO: In a real system, pre-orders are created by customers in the customer app.
class MockOrderRepository implements OrderRepository {
  final TableRepository _tableRepository;
  final StreamController<List<PreOrder>> _controller =
      StreamController<List<PreOrder>>.broadcast();

  final Map<String, List<PreOrderItem>> _mockItemsByReservationId = {
    'res_1': const [
      PreOrderItem(
        name: 'Woodfired Margherita Pizza',
        quantity: 2,
        unitPrice: 750.0,
      ),
      PreOrderItem(
        name: 'Iced Latte',
        quantity: 2,
        unitPrice: 320.0,
      ),
      PreOrderItem(
        name: 'Garlic Bread',
        quantity: 1,
        unitPrice: 280.0,
      ),
    ],
    'res_4': const [
      PreOrderItem(
        name: 'Chicken Momo (Steamed)',
        quantity: 3,
        unitPrice: 280.0,
      ),
      PreOrderItem(
        name: 'Veg Thukpa',
        quantity: 2,
        unitPrice: 350.0,
      ),
      PreOrderItem(
        name: 'Masala Chai',
        quantity: 6,
        unitPrice: 120.0,
      ),
      PreOrderItem(
        name: 'Chocolate Brownie',
        quantity: 1,
        unitPrice: 260.0,
      ),
    ],
  };

  MockOrderRepository({required TableRepository tableRepository})
      : _tableRepository = tableRepository {
    _tableRepository.watchOverview().listen((overviews) {
      if (!_controller.isClosed) {
        _controller.add(_buildOrdersFromOverviews(overviews));
      }
    });
  }

  List<PreOrder> _buildOrdersFromOverviews(List<TableOverview> overviews) {
    final List<PreOrder> orders = [];

    for (final overview in overviews) {
      for (final res in overview.reservations) {
        if (res.hasPreOrder) {
          final items = _mockItemsByReservationId[res.id] ??
              [
                PreOrderItem(
                  name: 'Standard Chef Special',
                  quantity: res.guests,
                  unitPrice: 500.0,
                ),
              ];

          orders.add(
            PreOrder(
              id: 'order_${res.id}',
              reservationId: res.id,
              tableId: overview.table.id,
              tableNumber: overview.table.number,
              customerName: res.customerName,
              guests: res.guests,
              reservationTime: res.time,
              items: items,
            ),
          );
        }
      }
    }

    orders.sort((a, b) => a.reservationTime.compareTo(b.reservationTime));
    return orders;
  }

  @override
  Stream<List<PreOrder>> watchPreOrders() async* {
    final initialOverviews = await _tableRepository.getOverview();
    yield _buildOrdersFromOverviews(initialOverviews);
    yield* _controller.stream;
  }

  @override
  Future<List<PreOrder>> getPreOrders() async {
    // TODO: Replace 400ms delay with backend API call
    await Future.delayed(const Duration(milliseconds: 400));
    final overviews = await _tableRepository.getOverview();
    return _buildOrdersFromOverviews(overviews);
  }
}
