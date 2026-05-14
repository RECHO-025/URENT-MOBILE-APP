import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class Unit {
  final int id;
  final String houseNo;
  final String description;
  final bool isOccupied;
  final int price;

  Unit({
    required this.id,
    required this.houseNo,
    required this.description,
    required this.isOccupied,
    required this.price,
  });

  factory Unit.fromJson(Map<String, dynamic> json) {
    return Unit(
      id:          int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      houseNo:     json['house_no']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      isOccupied:  (json['is_occupied']?.toString() ?? '0') == '1',
      price:       int.tryParse(json['price']?.toString() ?? '0') ?? 0,
    );
  }
}

class UnitsScreen extends StatefulWidget {
  final String shopId;
  final int categoryId;
  final String categoryName;

  const UnitsScreen({
    super.key,
    required this.shopId,
    required this.categoryId,
    required this.categoryName,
  });

  @override
  State<UnitsScreen> createState() => _UnitsScreenState();
}

class _UnitsScreenState extends State<UnitsScreen>
    with SingleTickerProviderStateMixin {
  late Future<List<Unit>> futureUnits;
  late TabController _tabController;

  // ── Design tokens ────────────────────────────────────────────
  static const _accent  = Color(0xFF5B4FE9);
  static const _bg      = Color(0xFFF7F8FA);
  static const _green   = Color(0xFF2ECC71);
  static const _red     = Color(0xFFE74C3C);
  static const _text    = Color(0xFF1A1A2E);
  static const _subtext = Color(0xFF8A8FA8);
  // ─────────────────────────────────────────────────────────────

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    futureUnits = fetchUnits();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<List<Unit>> fetchUnits() async {
    final response = await http.get(Uri.parse(
      "http://192.168.1.34/house_rental5/api/units.php"
          "?shopid=${widget.shopId}&category_id=${widget.categoryId}",
    ));

    if (response.statusCode != 200) {
      throw Exception("Server error: ${response.statusCode}");
    }

    final decoded = jsonDecode(response.body);

    List dataList = decoded is List ? decoded : decoded['data'] ?? [];
    return dataList.map<Unit>((e) => Unit.fromJson(e)).toList();
  }

  Future<void> _refresh() async {
    setState(() => futureUnits = fetchUnits());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: _text,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Units",
                style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 17,
                    color: _text)),
            Text(
              widget.categoryName,
              style: const TextStyle(fontSize: 11, color: _subtext),
            ),
          ],
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: FutureBuilder<List<Unit>>(
            future: futureUnits,
            builder: (context, snapshot) {
              final units     = snapshot.data ?? [];
              final occupied  = units.where((u) => u.isOccupied).length;
              final vacant    = units.where((u) => !u.isOccupied).length;

              return SizedBox(
                width: double.infinity,
                child: TabBar(
                  controller: _tabController,
                  isScrollable: false,
                  labelColor: _accent,
                  unselectedLabelColor: _subtext,
                  indicatorColor: _accent,
                  indicatorWeight: 3,
                  labelStyle: const TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 13),
                  tabs: [
                    Tab(text: "All (${units.length})"),
                    Tab(text: "Occupied ($occupied)"),
                    Tab(text: "Vacant ($vacant)"),
                  ],
                ),
              );
            },
          ),
        ),
      ),

      /*floatingActionButton: FloatingActionButton.extended(
        onPressed: () {},
        backgroundColor: _accent,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text("Add Unit",
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
      ),*/

      body: RefreshIndicator(
        color: _accent,
        onRefresh: _refresh,
        child: FutureBuilder<List<Unit>>(
          future: futureUnits,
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

            final all      = snapshot.data ?? [];
            final occupied = all.where((u) => u.isOccupied).toList();
            final vacant   = all.where((u) => !u.isOccupied).toList();

            return TabBarView(
              controller: _tabController,
              children: [
                _UnitList(units: all,      onRefresh: _refresh),
                _UnitList(units: occupied, onRefresh: _refresh),
                _UnitList(units: vacant,   onRefresh: _refresh),
              ],
            );
          },
        ),
      ),
    );
  }
}

// ── Unit list widget ──────────────────────────────────────────────────────────
class _UnitList extends StatelessWidget {
  final List<Unit> units;
  final Future<void> Function() onRefresh;

  static const _accent  = Color(0xFF5B4FE9);
  static const _green   = Color(0xFF2ECC71);
  static const _red     = Color(0xFFE74C3C);
  static const _text    = Color(0xFF1A1A2E);
  static const _subtext = Color(0xFF8A8FA8);

  const _UnitList({required this.units, required this.onRefresh});

  @override
  Widget build(BuildContext context) {
    if (units.isEmpty) {
      return const Center(
        child: Text("No units in this category",
            style: TextStyle(color: _subtext, fontSize: 14)),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
      itemCount: units.length,
      itemBuilder: (context, index) {
        final u = units[index];

        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: ListTile(
            contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 6),

            // Unit icon
            leading: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: _accent.withOpacity(0.08),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.door_front_door_outlined,
                  color: _accent, size: 22),
            ),

            // House number + description
            title: Text(
              u.houseNo,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 14,
                color: _text,
              ),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (u.description.isNotEmpty)
                  Text(
                    u.description,
                    style: const TextStyle(fontSize: 12, color: _subtext),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                Text(
                  "UGX ${u.price}",
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: _accent,
                  ),
                ),
              ],
            ),

            // Occupied / Vacant badge
            trailing: Container(
              padding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: u.isOccupied
                    ? _green.withOpacity(0.1)
                    : _red.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                u.isOccupied ? "Occupied" : "Vacant",
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: u.isOccupied ? _green : _red,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}


/*import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class Unit {
  final int id;
  final String houseNo;
  final String description;
  final String status;
  final String month;
  final String year;
  final int price;

  Unit({
    required this.id,
    required this.houseNo,
    required this.description,
    required this.status,
    required this.month,
    required this.year,
    required this.price,
  });

  factory Unit.fromJson(Map<String, dynamic> json) {
    return Unit(
      id: int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      houseNo: json['house_no']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      status: json['status']?.toString() ?? '0',
      month: json['month']?.toString() ?? '',
      year: json['year']?.toString() ?? '',
      price: int.tryParse(json['price']?.toString() ?? '0') ?? 0,
    );
  }
}

class UnitsScreen extends StatefulWidget {
  final String shopId;

  const UnitsScreen({super.key, required this.shopId});

  @override
  State<UnitsScreen> createState() => _UnitsScreenState();
}

class _UnitsScreenState extends State<UnitsScreen> {
  late Future<List<Unit>> futureUnits;

  @override
  void initState() {
    super.initState();
    futureUnits = fetchUnits();
  }

  Future<List<Unit>> fetchUnits() async {
    try {
      final response = await http.get(
        Uri.parse(
          "http://192.168.1.34/house_rental5/api/dashboard_Units.php?shopid=${widget.shopId}",
        ),
      );

      if (response.statusCode != 200) {
        throw Exception("Server error: ${response.statusCode}");
      }

      final decoded = jsonDecode(response.body);

      // ✅ FIX: handle both List or Map API responses safely
      List dataList = [];

      if (decoded is List) {
        dataList = decoded;
      } else if (decoded is Map && decoded['data'] is List) {
        dataList = decoded['data'];
      } else {
        throw Exception("Invalid API format");
      }

      return dataList
          .map<Unit>((e) => Unit.fromJson(e))
          .toList();

    } catch (e) {
      throw Exception("Failed to load Units: $e");
    }
  }

  Future<void> _refresh() async {
    setState(() {
      futureUnits = fetchUnits();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("My Units"),
        backgroundColor: const Color(0xFF357ABD),
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: FutureBuilder<List<Unit>>(
          future: futureUnits,
          builder: (context, snapshot) {

            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    snapshot.error.toString(),
                    style: const TextStyle(color: Colors.red),
                  ),
                ),
              );
            }

            final Units = snapshot.data ?? [];

            if (Units.isEmpty) {
              return const Center(child: Text("No Units found"));
            }

            return ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: Units.length,
              itemBuilder: (context, index) {
                final p = Units[index];

                return Card(
                  elevation: 3,
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.blue.withOpacity(0.2),
                      child: const Icon(Icons.home, color: Colors.blue),
                    ),
                    title: Text(
                      p.houseNo,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(p.description),
                        const SizedBox(height: 4),
                        Text(
                          "Status: ${p.status == '1' ? 'Active' : 'Inactive'}",
                        ),
                        Text("Period: ${p.month} ${p.year}"),
                      ],
                    ),
                    trailing: Text(
                      "UGX ${p.price}",
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}*/