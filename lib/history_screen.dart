import 'package:flutter/material.dart';
import 'models.dart';
import 'package:intl/intl.dart';

class HistoryScreen extends StatefulWidget {
  final List<OrderRecord> history;
  const HistoryScreen({super.key, required this.history});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  int _getDaysInMonth(int year, int month) {
    return DateTime(year, month + 1, 0).day;
  }

  double _getRevenueInRange(DateTime start, DateTime end) {
    return widget.history
        .where((order) => order.time.isAfter(start) && order.time.isBefore(end))
        .fold(0, (sum, order) => sum + order.totalAmount);
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final f = NumberFormat("#,###");

    final startOfThisMonth = DateTime(now.year, now.month, 1);
    final startOfLastMonth = DateTime(now.year, now.month - 1, 1);
    double revThisMonth = _getRevenueInRange(startOfThisMonth, now);
    double revLastMonth = _getRevenueInRange(startOfLastMonth, startOfThisMonth);

    int daysCount = _getDaysInMonth(now.year, now.month);
    
    // ĐÃ SỬA LỖI 'order' TẠI ĐÂY
    List<double> dailyData = List.generate(daysCount, (index) {
      int day = index + 1;
      return widget.history
          .where((o) => o.time.day == day && o.time.month == now.month && o.time.year == now.year)
          .fold(0.0, (sum, o) => sum + o.totalAmount); 
    });

    double maxRevenue = dailyData.isEmpty ? 1 : dailyData.reduce((a, b) => a > b ? a : b);
    if (maxRevenue == 0) maxRevenue = 1;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildTotalCard(revThisMonth, f),
            const SizedBox(height: 20),
            
            const Text("SO SÁNH TĂNG TRƯỞNG", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            const SizedBox(height: 10),
            _buildCompareWidget("Tháng này vs Tháng trước", revThisMonth, revLastMonth, f),

            const SizedBox(height: 25),
            Text("BIỂU ĐỒ THÁNG ${now.month} (Vuốt ngang)", 
                 style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.blueGrey)),
            const SizedBox(height: 10),

            // BIỂU ĐỒ CỘT
            Container(
              height: 250, 
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
              ),
              child: Scrollbar(
                thumbVisibility: true,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 15, left: 10, right: 10),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: List.generate(daysCount, (i) {
                        return _buildBarColumn(
                          day: i + 1,
                          value: dailyData[i],
                          maxHeight: 140,
                          relativeMax: maxRevenue,
                        );
                      }),
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 25),
            const Text("LỊCH SỬ ĐƠN HÀNG", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            const Divider(),

            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: widget.history.length,
              itemBuilder: (context, i) {
                final item = widget.history[i];
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const CircleAvatar(backgroundColor: Colors.orange, child: Icon(Icons.receipt, color: Colors.white, size: 20)),
                  title: Text(item.tableName, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(DateFormat('HH:mm - dd/MM/yyyy').format(item.time)),
                  trailing: Text("${f.format(item.totalAmount)}đ", style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBarColumn({required int day, required double value, required double maxHeight, required double relativeMax}) {
    double barHeight = (value / relativeMax) * maxHeight;
    bool isToday = day == DateTime.now().day;

    return Container(
      width: 40,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          if (value > 0)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: RotatedBox(
                quarterTurns: 3,
                child: Text("${(value / 1000).toInt()}k", 
                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: isToday ? Colors.blue : Colors.grey[700])),
              ),
            ),
          Container(
            height: barHeight < 5 && value > 0 ? 5 : barHeight,
            width: 16,
            decoration: BoxDecoration(
              color: isToday ? Colors.blue : Colors.orange.withOpacity(0.7),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
            ),
          ),
          const SizedBox(height: 8),
          Text("$day", style: TextStyle(fontSize: 11, fontWeight: isToday ? FontWeight.bold : FontWeight.normal)),
        ],
      ),
    );
  }

  Widget _buildTotalCard(double total, NumberFormat f) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFFFF8C00), Color(0xFFFF4500)]),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        children: [
          const Text("TỔNG DOANH THU THÁNG NÀY", style: TextStyle(color: Colors.white70, fontSize: 13)),
          const SizedBox(height: 5),
          Text("${f.format(total)}đ", style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w900)),
        ],
      ),
    );
  }

  Widget _buildCompareWidget(String title, double current, double previous, NumberFormat f) {
    double percent = previous > 0 ? ((current - previous) / previous) * 100 : (current > 0 ? 100 : 0);
    bool isUp = percent >= 0;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontSize: 12, color: Colors.grey)),
              Text("${f.format(current)}đ", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            ],
          ),
          Row(
            children: [
              Icon(isUp ? Icons.arrow_drop_up : Icons.arrow_drop_down, color: isUp ? Colors.green : Colors.red, size: 30),
              Text("${percent.toStringAsFixed(1)}%", 
                style: TextStyle(color: isUp ? Colors.green : Colors.red, fontSize: 14, fontWeight: FontWeight.bold)),
            ],
          ),
        ],
      ),
    );
  }
}