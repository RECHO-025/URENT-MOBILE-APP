import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'property_detail_screen.dart';

class Property {
  final int id;
  final String name;
  final int price;
  final int totalUnits;
  final int occupiedUnits;

  Property({
    required this.id,
    required this.name,
    required this.price,
    required this.totalUnits,
    required this.occupiedUnits,
  });

  factory Property.fromJson(Map<String, dynamic> json) {
    return Property(
      id: int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      name: json['name']?.toString() ?? '',
      price: (double.tryParse(json['cprice']?.toString() ?? '0') ?? 0).toInt(),
      totalUnits: int.tryParse(json['total_units']?.toString() ?? '0') ?? 0,
      occupiedUnits: int.tryParse(json['occupied_units']?.toString() ?? '0') ?? 0,
    );
  }
}

class PropertiesScreen extends StatefulWidget {
  final String shopId;

  const PropertiesScreen({super.key, required this.shopId});

  @override
  State<PropertiesScreen> createState() => _PropertiesScreenState();
}

class _PropertiesScreenState extends State<PropertiesScreen> {
  late Future<List<Property>> futureProperties;

  // ── Design tokens ───────────────────────────────────────────
  static const _bg      = Color(0xFFF7F8FA);
  static const _accent  = Color(0xFF5B4FE9);
  static const _green   = Color(0xFF2ECC71);
  static const _text    = Color(0xFF1A1A2E);
  static const _subtext = Color(0xFF8A8FA8);
  // ────────────────────────────────────────────────────────────

  /// Unique gradient per property (cycles through palette)
  static const List<List<Color>> _gradients = [
    [Color(0xFF667EEA), Color(0xFF764BA2)],
    [Color(0xFFF093FB), Color(0xFFF5576C)],
    [Color(0xFF4FACFE), Color(0xFF00F2FE)],
    [Color(0xFF43E97B), Color(0xFF38F9D7)],
    [Color(0xFFFA709A), Color(0xFFFEE140)],
    [Color(0xFFA18CD1), Color(0xFFFBC2EB)],
  ];

  @override
  void initState() {
    super.initState();
    futureProperties = fetchProperties();
  }

  Future<List<Property>> fetchProperties() async {
    try {
      final response = await http.get(
        Uri.parse(
          "http://192.168.1.34/house_rental5/api/dashboard_properties.php?shopid=${widget.shopId}",
        ),
      );

      if (response.statusCode != 200) {
        throw Exception("Server error: ${response.statusCode}");
      }

      final decoded = jsonDecode(response.body);

      List dataList = [];
      if (decoded is List) {
        dataList = decoded;
      } else if (decoded is Map && decoded['data'] is List) {
        dataList = decoded['data'];
      } else {
        throw Exception("Invalid API format");
      }

      return dataList.map<Property>((e) => Property.fromJson(e)).toList();
    } catch (e) {
      throw Exception("Failed to load properties: $e");
    }
  }

  Future<void> _refresh() async {
    setState(() {
      futureProperties = fetchProperties();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      // ── App Bar ──────────────────────────────────────────────
      appBar: AppBar(
        backgroundColor: _bg,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text(
          "My Properties",
          style: TextStyle(
            color: _text,
            fontWeight: FontWeight.w700,
            fontSize: 22,
          ),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: _accent,
              borderRadius: BorderRadius.circular(12),
            ),
            //child: const Icon(Icons.add, color: Colors.white, size: 22),
          ),
        ],
      ),

      // ── Body ─────────────────────────────────────────────────
      body: RefreshIndicator(
        color: _accent,
        onRefresh: _refresh,
        child: FutureBuilder<List<Property>>(
          future: futureProperties,
          builder: (context, snapshot) {

            // Loading
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(color: _accent, strokeWidth: 2.5),
              );
            }

            // Error
            if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.cloud_off_rounded,
                          size: 48, color: Colors.red.shade300),
                      const SizedBox(height: 12),
                      Text(
                        snapshot.error.toString(),
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.red, fontSize: 13),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _refresh,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _accent,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
                        ),
                        child: const Text("Retry"),
                      ),
                    ],
                  ),
                ),
              );
            }

            final properties = snapshot.data ?? [];

            // Empty
            if (properties.isEmpty) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.home_work_outlined,
                        size: 52, color: _accent.withOpacity(0.4)),
                    const SizedBox(height: 12),
                    const Text(
                      "No properties found",
                      style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: _subtext),
                    ),
                  ],
                ),
              );
            }

            // ── Property list ─────────────────────────────────
            return ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              itemCount: properties.length,
              itemBuilder: (context, index) {
                final p = properties[index];
                final gradient = _gradients[index % _gradients.length];


                return Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.06),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),

                  child: Row(
                    children: [
                      // ── Thumbnail ──────────────────────────
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => PropertyDetailScreen(
                                shopId:       widget.shopId,
                                categoryId:   p.id,
                                categoryName: p.name,
                              ),
                            ),
                          );
                        },
                        child: ClipRRect(
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(16),
                            bottomLeft: Radius.circular(16),
                          ),
                          child: Container(
                            width: 100,
                            height: 100,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: gradient,
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                            ),
                            child: Center(
                              child: Text(
                                p.name.isNotEmpty
                                    ? p.name[0].toUpperCase()
                                    : "P",
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 36,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),

                      // ── Details ────────────────────────────
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Name
                              Text(
                                p.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15,
                                  color: _text,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),

                              // Price per unit
                              Text(
                                "UGX ${_formatPrice(p.price)} / unit",
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: _subtext,
                                ),
                              ),
                              const SizedBox(height: 10),

                              // Units chips row
                              Row(
                                children: [
                                  _UnitChip(
                                    icon: Icons.domain_rounded,
                                    label: "${p.totalUnits} Units",
                                    color: _accent,
                                  ),
                                  const SizedBox(width: 8),
                                  _UnitChip(
                                    icon: Icons.people_alt_rounded,
                                    label: "${p.occupiedUnits} Occupied",
                                    color: _green,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  String _formatPrice(int price) {
    return price.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (m) => '${m[1]},',
    );
  }
}

// ── Small unit info chip ─────────────────────────────────────────────────────
class _UnitChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _UnitChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: color),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: color,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
