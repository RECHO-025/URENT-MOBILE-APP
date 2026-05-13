import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class ReportsScreen extends StatefulWidget {
  final String shopId;

  const ReportsScreen({super.key, required this.shopId});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  Map<String, dynamic> report = {};
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchReport();
  }

  Future<void> fetchReport() async {
    try {
      final response = await http.get(
        Uri.parse(
          "http://192.168.1.145/house_rental5/api/report.php?shopid=${widget.shopId}",
        ),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        setState(() {
          report = data['data'];
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Landlord Report"),
        backgroundColor: const Color(0xFF357ABD),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
        onRefresh: fetchReport,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [

            _card("Total Payments",
                "UGX ${report['total_payments'] ?? 0}", Colors.blue),

            _card("Rent Collected",
                "UGX ${report['rent'] ?? 0}", Colors.green),

            _card("Utilities",
                "UGX ${report['utilities'] ?? 0}", Colors.orange),

            _card("Wallet Balance",
                "UGX ${report['wallet_balance'] ?? 0}", Colors.purple),

            _card("Total Houses",
                "${report['total_houses'] ?? 0}", Colors.teal),

            const SizedBox(height: 20),

            const Text(
              "Monthly Breakdown",
              style: TextStyle(
                  fontSize: 16, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 10),

            ...List.generate(
              (report['monthly'] ?? []).length,
                  (index) {
                final m = report['monthly'][index];

                return Card(
                  child: ListTile(
                    title: Text(m['Month']),
                    trailing: Text("UGX ${m['total']}"),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _card(String title, String value, Color color) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(0.2),
          child: Icon(Icons.bar_chart, color: color),
        ),
        title: Text(title),
        trailing: Text(
          value,
          style: const TextStyle(
              fontWeight: FontWeight.bold, fontSize: 16),
        ),
      ),
    );
  }
}