import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../../../app_theme.dart';

class CustomerBookingsSheet extends StatelessWidget {
  final String restaurantId;
  final String restaurantName;

  const CustomerBookingsSheet({
    super.key,
    required this.restaurantId,
    required this.restaurantName,
  });

  String _formatDate(String isoOrStr) {
    try {
      final dt = DateTime.parse(isoOrStr);
      const months = [
        'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
      ];
      return '${dt.day} ${months[dt.month - 1]}, ${dt.year}';
    } catch (_) {
      return isoOrStr;
    }
  }

  Future<void> _updateStatus(BuildContext context, String docId, String newStatus, String bookingId) async {
    try {
      await FirebaseFirestore.instance.collection('bookings').doc(docId).update({
        'status': newStatus,
      });
      Fluttertoast.showToast(
        msg: 'Booking $bookingId marked as $newStatus',
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: Colors.green,
        textColor: Colors.white,
      );
    } catch (e) {
      Fluttertoast.showToast(
        msg: 'Failed to update booking status',
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: const BoxDecoration(
        color: AppColors.bgCream,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 12),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.inputBorder,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Customer Bookings',
                      style: AppTheme.dmSans(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textCharcoal,
                      ),
                    ),
                    Text(
                      restaurantName.isNotEmpty ? restaurantName : 'Your Restaurant',
                      style: AppTheme.inter(
                        fontSize: 13,
                        color: AppColors.mutedGray,
                      ),
                    ),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded, color: AppColors.textCharcoal),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          const Divider(color: AppColors.inputBorder, height: 24),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('bookings').snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: AppColors.primaryOrange),
                  );
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return _buildEmptyState();
                }

                final allDocs = snapshot.data!.docs;
                final rId = restaurantId.trim();
                final rName = restaurantName.trim().toLowerCase();

                final filteredDocs = allDocs.where((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  final bRestId = (data['restaurantId'] as String? ?? '').trim();
                  final bRestName = (data['restaurantName'] as String? ?? '').trim().toLowerCase();

                  if (rId.isNotEmpty && bRestId == rId) return true;
                  if (rName.isNotEmpty && bRestName == rName) return true;
                  return rId.isEmpty && rName.isEmpty;
                }).toList();

                if (filteredDocs.isEmpty) {
                  return _buildEmptyState();
                }

                return ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  itemCount: filteredDocs.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 14),
                  itemBuilder: (context, index) {
                    final doc = filteredDocs[index];
                    final data = doc.data() as Map<String, dynamic>;

                    final docId = doc.id;
                    final bookingId = data['bookingId'] as String? ?? docId;
                    final customerName = data['customerName'] as String? ?? 'Customer';
                    final customerContact = data['customerContact'] as String? ?? '';
                    final customerEmail = data['customerEmail'] as String? ?? '';
                    final tableNum = data['tableNumber'] ?? 1;
                    final tableSeats = data['tableSeats'] ?? 4;
                    final dateStr = data['date'] as String? ?? '';
                    final timeStr = data['time'] as String? ?? '';
                    final guests = data['guests'] ?? 2;
                    final status = data['status'] as String? ?? 'Confirmed';

                    Color statusBg = Colors.green.withValues(alpha: 0.15);
                    Color statusTextColor = Colors.green.shade800;
                    if (status.toLowerCase() == 'completed') {
                      statusBg = Colors.blue.withValues(alpha: 0.15);
                      statusTextColor = Colors.blue.shade800;
                    } else if (status.toLowerCase() == 'cancelled') {
                      statusBg = Colors.red.withValues(alpha: 0.15);
                      statusTextColor = Colors.red.shade800;
                    }

                    return Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: AppColors.inputBorder),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.03),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  const Icon(Icons.bookmark_rounded, color: AppColors.burntOrange, size: 20),
                                  const SizedBox(width: 6),
                                  Text(
                                    bookingId,
                                    style: AppTheme.dmSans(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.burntOrange,
                                    ),
                                  ),
                                ],
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: statusBg,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  status,
                                  style: AppTheme.inter(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: statusTextColor,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          const Divider(height: 1, color: AppColors.inputBorder),
                          const SizedBox(height: 12),

                          // Customer details
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 18,
                                backgroundColor: AppColors.softCreamCard,
                                child: const Icon(Icons.person_rounded, color: AppColors.textCharcoal, size: 20),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      customerName,
                                      style: AppTheme.inter(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.textCharcoal,
                                      ),
                                    ),
                                    if (customerContact.isNotEmpty || customerEmail.isNotEmpty)
                                      Text(
                                        customerContact.isNotEmpty ? customerContact : customerEmail,
                                        style: AppTheme.inter(
                                          fontSize: 13,
                                          color: AppColors.mutedGray,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 12),

                          // Booking details
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.bgCream,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              children: [
                                Row(
                                  children: [
                                    const Icon(Icons.table_restaurant_rounded, size: 16, color: AppColors.burntOrange),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Table #$tableNum ($tableSeats Seats)',
                                      style: AppTheme.inter(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.textCharcoal,
                                      ),
                                    ),
                                    const Spacer(),
                                    const Icon(Icons.group_rounded, size: 16, color: AppColors.mutedGray),
                                    const SizedBox(width: 4),
                                    Text(
                                      '$guests guests',
                                      style: AppTheme.inter(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w500,
                                        color: AppColors.textCharcoal,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    const Icon(Icons.calendar_today_rounded, size: 16, color: AppColors.mutedGray),
                                    const SizedBox(width: 8),
                                    Text(
                                      _formatDate(dateStr),
                                      style: AppTheme.inter(
                                        fontSize: 13,
                                        color: AppColors.textCharcoal,
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    const Icon(Icons.access_time_rounded, size: 16, color: AppColors.mutedGray),
                                    const SizedBox(width: 4),
                                    Text(
                                      timeStr,
                                      style: AppTheme.inter(
                                        fontSize: 13,
                                        color: AppColors.textCharcoal,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),

                          if (status.toLowerCase() == 'confirmed') ...[
                            const SizedBox(height: 14),
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton(
                                    onPressed: () => _updateStatus(context, docId, 'Cancelled', bookingId),
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: AppColors.errorRed,
                                      side: const BorderSide(color: AppColors.errorRed),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                      padding: const EdgeInsets.symmetric(vertical: 10),
                                    ),
                                    child: Text(
                                      'Cancel',
                                      style: AppTheme.inter(fontSize: 13, fontWeight: FontWeight.w600),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: ElevatedButton(
                                    onPressed: () => _updateStatus(context, docId, 'Completed', bookingId),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.primaryOrange,
                                      foregroundColor: AppColors.textCharcoal,
                                      elevation: 0,
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                      padding: const EdgeInsets.symmetric(vertical: 10),
                                    ),
                                    child: Text(
                                      'Complete',
                                      style: AppTheme.inter(fontSize: 13, fontWeight: FontWeight.w700),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.burntOrange.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.event_seat_rounded,
                size: 48,
                color: AppColors.burntOrange,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'No Customer Bookings Yet',
              style: AppTheme.dmSans(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.textCharcoal,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Bookings submitted by customers for your restaurant will appear here in real-time.',
              style: AppTheme.inter(
                fontSize: 14,
                color: AppColors.mutedGray,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
