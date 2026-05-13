import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class PaymentsScreen extends StatefulWidget {
  final String shopId;

  const PaymentsScreen({Key? key, required this.shopId}) : super(key: key);

  @override
  State<PaymentsScreen> createState() => _PaymentsScreenState();
}

class _PaymentsScreenState extends State<PaymentsScreen> {

  // ── Brand colours ──────────────────────────────────────────
  static const Color _primary      = Color(0xFF357ABD);
  static const Color _primaryDark  = Color(0xFF1E4F82);
  static const Color _accent       = Color(0xFF4FC3F7);
  static const Color _success      = Color(0xFF2ECC71);
  static const Color _successLight = Color(0xFFE9FAF2);
  static const Color _surface      = Color(0xFFF4F7FB);
  static const Color _cardBg       = Color(0xFFFFFFFF);
  static const Color _textPrimary  = Color(0xFF1A2D45);
  static const Color _textMuted    = Color(0xFF6B7E94);
  static const Color _divider      = Color(0xFFE3EAF2);
  // ───────────────────────────────────────────────────────────

  final String baseUrl = "http://192.168.1.145/house_rental5/api/";

  List payments = [];
  bool isLoading = true;
  String errorMessage = "";

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    try {
      final url = Uri.parse(
        "${baseUrl}payments.php?shopid=${widget.shopId}",
      );

      final response = await http.get(url);

      if (response.statusCode != 200) {
        setState(() {
          isLoading = false;
          errorMessage = "Server error: ${response.statusCode}";
        });
        return;
      }

      final decoded = jsonDecode(response.body);

      List dataList = [];

      if (decoded is Map && decoded["status"] == "success") {
        dataList = decoded["data"] ?? [];
      } else if (decoded is List) {
        dataList = decoded;
      } else {
        throw Exception("Invalid API format");
      }

      setState(() {
        payments = dataList;
        isLoading = false;
        errorMessage = "";
      });

    } catch (e) {
      setState(() {
        isLoading = false;
        errorMessage = e.toString();
      });
    }
  }

  Future<void> refresh() async {
    setState(() {
      isLoading = true;
    });
    await loadData();
  }

  // ── Format amount with commas ───────────────────────────────
  String _formatAmount(dynamic raw) {
    try {
      final num val = num.parse(raw.toString());
      final parts = val.toStringAsFixed(0).split('');
      final result = StringBuffer();
      for (int i = 0; i < parts.length; i++) {
        if (i > 0 && (parts.length - i) % 3 == 0) result.write(',');
        result.write(parts[i]);
      }
      return result.toString();
    } catch (_) {
      return raw?.toString() ?? '0';
    }
  }

  // ── Payment mode chip colour ────────────────────────────────
  Color _modeColor(String mode) {
    switch (mode.toLowerCase()) {
      case 'cash':        return const Color(0xFF2ECC71);
      case 'mobile money':
      case 'momo':        return const Color(0xFFE67E22);
      case 'bank':        return const Color(0xFF357ABD);
      default:            return const Color(0xFF6B7E94);
    }
  }

  // ── Total of visible payments ───────────────────────────────
  num _total() {
    num sum = 0;
    for (final p in payments) {
      try { sum += num.parse(p['amount'].toString()); } catch (_) {}
    }
    return sum;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _surface,

      // ── Gradient AppBar ──────────────────────────────────────
      appBar: AppBar(
        elevation: 0,
        toolbarHeight: 70,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [_primaryDark, _primary],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text(
              "Payments Report",
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.4,
              ),
            ),
            SizedBox(height: 2),
            Text(
              "Transaction history",
              style: TextStyle(
                color: Colors.white60,
                fontSize: 12,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: Colors.white),
            onPressed: refresh,
            tooltip: "Refresh",
          ),
          const SizedBox(width: 8),
        ],
      ),

      body: RefreshIndicator(
        color: _primary,
        onRefresh: refresh,

        // ── Loading ────────────────────────────────────────────
        child: isLoading
            ? const Center(
          child: CircularProgressIndicator(
            color: _primary,
            strokeWidth: 2.5,
          ),
        )

        // ── Error ──────────────────────────────────────────
            : errorMessage.isNotEmpty
            ? Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.wifi_off_rounded,
                    size: 40,
                    color: Colors.red.shade400,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  "Connection Error",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: _textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  errorMessage,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.red.shade400,
                  ),
                ),
              ],
            ),
          ),
        )

        // ── Empty ──────────────────────────────────────────
            : payments.isEmpty
            ? Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: _primary.withOpacity(0.08),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.receipt_long_outlined,
                  size: 48,
                  color: _primary,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                "No payments found",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: _textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                "Payments will appear here once recorded",
                style: TextStyle(fontSize: 13, color: _textMuted),
              ),
            ],
          ),
        )

        // ── List ───────────────────────────────────────────
            : Column(
          children: [

            // ── Summary banner ─────────────────────────────
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: 20, vertical: 14,
              ),
              decoration: const BoxDecoration(
                color: _cardBg,
                border: Border(
                  bottom: BorderSide(color: _divider, width: 1),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: _success,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        "${payments.length} transaction${payments.length != 1 ? 's' : ''}",
                        style: const TextStyle(
                          fontSize: 13,
                          color: _textMuted,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    "Total: UGX ${_formatAmount(_total())}",
                    style: const TextStyle(
                      fontSize: 13,
                      color: _primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),

            // ── Payment cards ──────────────────────────────
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                itemCount: payments.length,
                itemBuilder: (context, index) {
                  final item = payments[index] ?? {};
                  final mode = item['Mode_pay']?.toString() ?? '';
                  final modeColor = _modeColor(mode);

                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: _cardBg,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: _primary.withOpacity(0.07),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Material(
                      color: Colors.transparent,
                      borderRadius: BorderRadius.circular(16),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () {},
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [

                              // ── Green icon box ─────────────
                              Container(
                                width: 52,
                                height: 52,
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color(0xFF27AE60),
                                      Color(0xFF2ECC71),
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: const Center(
                                  child: Icon(
                                    Icons.payments_outlined,
                                    color: Colors.white,
                                    size: 24,
                                  ),
                                ),
                              ),

                              const SizedBox(width: 14),

                              // ── Details ────────────────────
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                  CrossAxisAlignment.start,
                                  children: [

                                    // Amount
                                    Text(
                                      "UGX ${_formatAmount(item['amount'] ?? '0')}",
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w800,
                                        color: _textPrimary,
                                        letterSpacing: 0.3,
                                      ),
                                    ),
                                    const SizedBox(height: 4),

                                    // Paid by
                                    Text(
                                      "Paid by: ${item['paid_by'] ?? '—'}",
                                      style: const TextStyle(
                                        fontSize: 13,
                                        color: _textMuted,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    const SizedBox(height: 2),

                                    // Date row
                                    Row(
                                      children: [
                                        const Icon(
                                          Icons.calendar_today_outlined,
                                          size: 12,
                                          color: _textMuted,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          item['Trans_date'] ?? '—',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: _textMuted,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),

                              // ── Mode chip ──────────────────
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: modeColor.withOpacity(0.10),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: modeColor.withOpacity(0.30),
                                    width: 1,
                                  ),
                                ),
                                child: Text(
                                  mode.isNotEmpty ? mode : "—",
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: modeColor,
                                    letterSpacing: 0.3,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}