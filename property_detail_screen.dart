import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'unit_screen.dart'; // Fixed import name from units_screen.dart to unit_screen.dart
import 'tenant_screen.dart';

class PropertyDetail {
  final int id;
  final String name;
  final int cprice;
  final int totalUnits;
  final int occupiedUnits;

  PropertyDetail({
    required this.id,
    required this.name,
    required this.cprice,
    required this.totalUnits,
    required this.occupiedUnits,
  });

  factory PropertyDetail.fromJson(Map<String, dynamic> json) {
    return PropertyDetail(
      id:            int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      name:          json['name']?.toString() ?? '',
      cprice:        (double.tryParse(json['cprice']?.toString() ?? '0') ?? 0).toInt(),
      totalUnits:    int.tryParse(json['total_units']?.toString() ?? '0') ?? 0,
      occupiedUnits: int.tryParse(json['occupied_units']?.toString() ?? '0') ?? 0,
    );
  }

  int get vacantUnits => totalUnits - occupiedUnits;
  double get occupancyPct =>
      totalUnits == 0 ? 0 : (occupiedUnits / totalUnits) * 100;
}

class PropertyDetailScreen extends StatefulWidget {
  final String shopId;
  final int categoryId;
  final String categoryName; // passed from list for instant title

  const PropertyDetailScreen({
    super.key,
    required this.shopId,
    required this.categoryId,
    required this.categoryName,
  });

  @override
  State<PropertyDetailScreen> createState() => _PropertyDetailScreenState();
}

class _PropertyDetailScreenState extends State<PropertyDetailScreen> {
  late Future<PropertyDetail> futureDetail;

  // ── Design tokens ────────────────────────────────────────────
  static const _accent  = Color(0xFF5B4FE9);
  static const _bg      = Color(0xFFF7F8FA);
  static const _text    = Color(0xFF1A1A2E);
  static const _subtext = Color(0xFF8A8FA8);
  static const _green   = Color(0xFF2ECC71);
  // ─────────────────────────────────────────────────────────────

  @override
  void initState() {
    super.initState();
    futureDetail = fetchDetail();
  }

  Future<PropertyDetail> fetchDetail() async {
    final response = await http.get(Uri.parse(
      "http://192.168.1.34/house_rental5/api/property_details.php"
          "?shopid=${widget.shopId}&category_id=${widget.categoryId}",
    ));

    if (response.statusCode != 200) {
      throw Exception("Server error: ${response.statusCode}");
    }

    final decoded = jsonDecode(response.body);
    if (decoded == null || decoded.isEmpty) {
      throw Exception("Property not found");
    }

    return PropertyDetail.fromJson(decoded);
  }

  void _goToUnits(PropertyDetail detail) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => UnitsScreen(
          shopId:       widget.shopId,
          categoryId:   widget.categoryId,
          categoryName: detail.name,
        ),
      ),
    );
  }

  void _goToTenants(PropertyDetail detail) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TenantScreen(
          shopId:       widget.shopId,
          categoryId:   widget.categoryId,
          categoryName: detail.name,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: FutureBuilder<PropertyDetail>(
        future: futureDetail,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
                child: CircularProgressIndicator(color: _accent));
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(snapshot.error.toString(),
                  style: const TextStyle(color: Colors.red)),
            );
          }

          final d = snapshot.data!;

          return CustomScrollView(
            slivers: [
              // ── Hero App Bar ──────────────────────────────
              SliverAppBar(
                expandedHeight: 220,
                pinned: true,
                backgroundColor: _accent,
                foregroundColor: Colors.white,
                /*actions: [
                  IconButton(
                    icon: const Icon(Icons.edit_outlined),
                    onPressed: () {},
                  ),
                ],*/
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      // Gradient placeholder (swap with Image.network if unit_img exists)
                      Container(
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                        ),
                      ),
                      // Darkening scrim at bottom
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              Colors.black.withOpacity(0.45),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ── Name & Price ──────────────────────
                      Text(
                        d.name,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: _text,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "UGX ${_fmt(d.cprice)} / unit",
                        style: const TextStyle(
                            fontSize: 13, color: _subtext),
                      ),
                      const SizedBox(height: 24),

                      // ── Stats row ─────────────────────────
                      Row(
                        children: [
                          _StatBox(
                            value: "${d.totalUnits}",
                            label: "Total Units",
                            color: _accent,
                          ),
                          const SizedBox(width: 12),
                          _StatBox(
                            value: "${d.occupiedUnits}",
                            label: "Occupied",
                            color: _green,
                          ),
                          const SizedBox(width: 12),
                          _StatBox(
                            value: "${d.occupancyPct.toStringAsFixed(0)}%",
                            label: "Occupancy",
                            color: Colors.orange,
                          ),
                        ],
                      ),
                      const SizedBox(height: 28),

                      // ── Menu items ────────────────────────
                      _MenuItem(
                        icon: Icons.door_front_door_outlined,
                        label: "Units",
                        badge: "${d.totalUnits}",
                        onTap: () => _goToUnits(d),
                      ),
                      _MenuItem(
                        icon: Icons.people_outline,
                        label: "Tenants",
                        badge: "${d.occupiedUnits}",
                        onTap: () => _goToTenants(d),
                      ),
                      /*_MenuItem(
                        icon: Icons.payment_outlined,
                        label: "Payments",
                        onTap: () {},
                      ),*/
                      /*_MenuItem(
                        icon: Icons.build_outlined,
                        label: "Maintenance Requests",
                        onTap: () {},
                      ),*/

                      const SizedBox(height: 32),

                      // ── Edit button ───────────────────────
                     /* SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {},
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _accent,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: const Text(
                            "Edit Property",
                            style: TextStyle(
                                fontSize: 15, fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),*/
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  String _fmt(int n) => n
      .toString()
      .replaceAllMapped(
    RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
        (m) => '${m[1]},',
  );
}

// ── Reusable stat box ─────────────────────────────────────────────────────────
class _StatBox extends StatelessWidget {
  final String value;
  final String label;
  final Color color;

  const _StatBox(
      {required this.value, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(
          children: [
            Text(value,
                style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: color)),
            const SizedBox(height: 4),
            Text(label,
                style: const TextStyle(fontSize: 11, color: Color(0xFF8A8FA8))),
          ],
        ),
      ),
    );
  }
}

// ── Reusable menu item ────────────────────────────────────────────────────────
class _MenuItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? badge;
  final VoidCallback onTap;

  const _MenuItem(
      {required this.icon,
        required this.label,
        this.badge,
        required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFF5B4FE9).withOpacity(0.08),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: const Color(0xFF5B4FE9), size: 20),
          ),
          title: Text(label,
              style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                  color: Color(0xFF1A1A2E))),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (badge != null)
                Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xFF5B4FE9).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(badge!,
                      style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF5B4FE9))),
                ),
              const SizedBox(width: 6),
              const Icon(Icons.chevron_right_rounded,
                  color: Color(0xFF8A8FA8)),
            ],
          ),
          onTap: onTap,
        ),
        const Divider(height: 1, color: Color(0xFFEEEFF4)),
      ],
    );
  }
}
