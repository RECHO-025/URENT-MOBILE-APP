import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class AllUnit {
  final int id;
  final String houseNo;
  final String description;
  final bool isOccupied;
  final int price;

  AllUnit({
    required this.id,
    required this.houseNo,
    required this.description,
    required this.isOccupied,
    required this.price,
  });

  factory AllUnit.fromJson(Map<String, dynamic> json) {
    return AllUnit(
      id: int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      houseNo: json['house_no']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      isOccupied: (json['is_occupied']?.toString() ?? '0') == '1',
      price: int.tryParse(json['price']?.toString() ?? '0') ?? 0,
    );
  }
}

class AllUnitsScreen extends StatefulWidget {
  final String shopId;
  final int categoryId;     // not used, kept for compatibility
  final String categoryName;

  const AllUnitsScreen({
    super.key,
    required this.shopId,
    required this.categoryId,
    required this.categoryName,
  });

  @override
  State<AllUnitsScreen> createState() => _AllUnitsScreenState();
}

class _AllUnitsScreenState extends State<AllUnitsScreen>
    with SingleTickerProviderStateMixin {
  late Future<List<AllUnit>> futureUnits;
  late TabController _tabController;

  static const _accent = Color(0xFF5B4FE9);
  static const _bg = Color(0xFFF7F8FA);
  static const _green = Color(0xFF2ECC71);
  static const _red = Color(0xFFE74C3C);
  static const _text = Color(0xFF1A1A2E);
  static const _subtext = Color(0xFF8A8FA8);

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    futureUnits = fetchAllUnits();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<List<AllUnit>> fetchAllUnits() async {
    final response = await http.get(Uri.parse(
      "http://192.168.1.145/house_rental5/api/all_units.php?shopid=${widget.shopId}",
    ));

    if (response.statusCode != 200) {
      throw Exception("Server error: ${response.statusCode}");
    }

    final decoded = jsonDecode(response.body);
    if (decoded is Map && decoded.containsKey('error')) {
      throw Exception(decoded['error']);
    }

    List dataList = decoded is List ? decoded : [];
    return dataList.map<AllUnit>((e) => AllUnit.fromJson(e)).toList();
  }

  Future<void> _refresh() async {
    setState(() => futureUnits = fetchAllUnits());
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
            const Text("All Units",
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
          child: FutureBuilder<List<AllUnit>>(
            future: futureUnits,
            builder: (context, snapshot) {
              final units = snapshot.data ?? [];
              final occupied = units.where((u) => u.isOccupied).length;
              final vacant = units.where((u) => !u.isOccupied).length;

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
      body: RefreshIndicator(
        color: _accent,
        onRefresh: _refresh,
        child: FutureBuilder<List<AllUnit>>(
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

            final all = snapshot.data ?? [];
            final occupied = all.where((u) => u.isOccupied).toList();
            final vacant = all.where((u) => !u.isOccupied).toList();

            return TabBarView(
              controller: _tabController,
              children: [
                _AllUnitList(units: all, onRefresh: _refresh),
                _AllUnitList(units: occupied, onRefresh: _refresh),
                _AllUnitList(units: vacant, onRefresh: _refresh),
              ],
            );
          },
        ),
      ),
    );
  }
}

// Reusable unit list widget (same design as your existing _UnitList)
class _AllUnitList extends StatelessWidget {
  final List<AllUnit> units;
  final Future<void> Function() onRefresh;

  static const _accent = Color(0xFF5B4FE9);
  static const _green = Color(0xFF2ECC71);
  static const _red = Color(0xFFE74C3C);
  static const _text = Color(0xFF1A1A2E);
  static const _subtext = Color(0xFF8A8FA8);

  const _AllUnitList({required this.units, required this.onRefresh});

  @override
  Widget build(BuildContext context) {
    if (units.isEmpty) {
      return const Center(
        child: Text("No units found",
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
                  "UGX ${_formatPrice(u.price)}",
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: _accent,
                  ),
                ),
              ],
            ),
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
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

  String _formatPrice(int price) {
    return price.toString().replaceAllMapped(
        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},');
  }
}