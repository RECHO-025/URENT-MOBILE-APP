import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

// ── Data model ────────────────────────────────────────────────────────────────
class TenantUnit {
  final String houseNo;
  final String description;
  final String firstName;
  final String middleName;
  final String lastName;
  final int tenantId;
  final String category;
  final double monthlyRent;

  TenantUnit({
    required this.houseNo,
    required this.description,
    required this.firstName,
    required this.middleName,
    required this.lastName,
    required this.tenantId,
    required this.category,
    required this.monthlyRent,
  });

  String get fullName =>
      [firstName, middleName, lastName].where((s) => s.isNotEmpty).join(' ');

  String get initials {
    final parts = [firstName, lastName].where((s) => s.isNotEmpty).toList();
    return parts.map((p) => p[0].toUpperCase()).join();
  }

  factory TenantUnit.fromJson(Map<String, dynamic> json) {
    return TenantUnit(
      houseNo:     json['house_no']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      firstName:   json['firstname']?.toString() ?? '',
      middleName:  json['middlename']?.toString() ?? '',
      lastName:    json['lastname']?.toString() ?? '',
      tenantId:    int.tryParse(json['tenant_id']?.toString() ?? '0') ?? 0,
      category:    json['category']?.toString() ?? '',
      monthlyRent: double.tryParse(json['monthly_rent']?.toString() ?? '0') ?? 0,
    );
  }
}

// ── Screen ────────────────────────────────────────────────────────────────────
class TenantScreen extends StatefulWidget {
  final String shopId;
  final int categoryId;
  final String categoryName;

  const TenantScreen({
    super.key,
    required this.shopId,
    required this.categoryId,
    required this.categoryName,
  });

  @override
  State<TenantScreen> createState() => _TenantScreenState();
}

class _TenantScreenState extends State<TenantScreen> {
  // ── Design tokens (mirror property_detail_screen) ──────────────────────────
  static const _accent  = Color(0xFF5B4FE9);
  static const _bg      = Color(0xFFF7F8FA);
  static const _text    = Color(0xFF1A1A2E);
  static const _subtext = Color(0xFF8A8FA8);
  static const _green   = Color(0xFF2ECC71);
  static const _card    = Colors.white;

  // Avatar palette – cycles through for visual variety
  static const _avatarColors = [
    Color(0xFF5B4FE9), Color(0xFF2ECC71), Color(0xFFFF6B6B),
    Color(0xFFF7B731), Color(0xFF00B5D8), Color(0xFFE056E0),
  ];

  // ── State ──────────────────────────────────────────────────────────────────
  late Future<List<TenantUnit>> _futureTenants;
  final TextEditingController _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void initState() {
    super.initState();
    _futureTenants = _fetchTenants();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  // ── API call ───────────────────────────────────────────────────────────────
  Future<List<TenantUnit>> _fetchTenants() async {
    final uri = Uri.parse(
      "http://192.168.1.34/house_rental5/api/tenants_by_category.php"
          "?shopid=${widget.shopId}&category_id=${widget.categoryId}",
    );

    final response = await http.get(uri);

    if (response.statusCode != 200) {
      throw Exception("Server error: ${response.statusCode}");
    }

    final decoded = jsonDecode(response.body);
    if (decoded == null) throw Exception("Empty response");

    if (decoded is Map && decoded['error'] != null) {
      throw Exception(decoded['error']);
    }

    return (decoded as List)
        .map((e) => TenantUnit.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  // ── Filtered list ──────────────────────────────────────────────────────────
  List<TenantUnit> _filtered(List<TenantUnit> all) {
    if (_query.isEmpty) return all;
    final q = _query.toLowerCase();
    return all.where((t) =>
        t.houseNo.toLowerCase().contains(q) ||
        t.fullName.toLowerCase().contains(q) ||
        t.description.toLowerCase().contains(q)).toList();
  }

  // ── Helpers ────────────────────────────────────────────────────────────────
  String _fmt(double n) => n
      .toInt()
      .toString()
      .replaceAllMapped(
        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
        (m) => '${m[1]},',
      );

  Color _avatarColor(int index) => _avatarColors[index % _avatarColors.length];

  // ── Build ──────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: FutureBuilder<List<TenantUnit>>(
        future: _futureTenants,
        builder: (context, snapshot) {
          // ── Loading ──────────────────────────────────────────────────────
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: _accent),
            );
          }

          // ── Error ────────────────────────────────────────────────────────
          if (snapshot.hasError) {
            return _ErrorView(
              message: snapshot.error.toString(),
              onRetry: () => setState(() {
                _futureTenants = _fetchTenants();
              }),
            );
          }

          final all      = snapshot.data!;
          final tenants  = _filtered(all);
          final total    = all.length;

          return CustomScrollView(
            slivers: [
              // ── App Bar ────────────────────────────────────────────────
              SliverAppBar(
                expandedHeight: 180,
                pinned: true,
                backgroundColor: _accent,
                foregroundColor: Colors.white,
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      Container(
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Color(0xFF5B4FE9), Color(0xFF3B3A9E)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                        ),
                      ),
                      // Subtle pattern overlay
                      Opacity(
                        opacity: 0.06,
                        child: GridView.builder(
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 8,
                          ),
                          itemBuilder: (_, __) => Container(
                            margin: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.white, width: 0.5),
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                      ),
                      // Header content
                      Positioned(
                        left: 20,
                        right: 20,
                        bottom: 20,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              widget.categoryName,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                const Icon(Icons.people_outline,
                                    color: Colors.white70, size: 14),
                                const SizedBox(width: 4),
                                Text(
                                  "$total occupied unit${total == 1 ? '' : 's'}",
                                  style: const TextStyle(
                                      color: Colors.white70, fontSize: 12),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // ── Search bar ─────────────────────────────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: _SearchBar(
                    controller: _searchCtrl,
                    onChanged: (v) => setState(() => _query = v),
                  ),
                ),
              ),

              // ── Summary chips ──────────────────────────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: Row(
                    children: [
                      _Chip(
                        icon: Icons.people_alt_outlined,
                        label: "$total Tenants",
                        color: _accent,
                      ),
                      const SizedBox(width: 8),
                      _Chip(
                        icon: Icons.door_front_door_outlined,
                        label: "${tenants.length} Shown",
                        color: _green,
                      ),
                    ],
                  ),
                ),
              ),

              // ── Empty state ────────────────────────────────────────────
              if (tenants.isEmpty)
                SliverFillRemaining(
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.search_off_rounded,
                            size: 64, color: _subtext.withOpacity(0.4)),
                        const SizedBox(height: 12),
                        Text(
                          _query.isEmpty
                              ? "No occupied units found"
                              : "No results for \"$_query\"",
                          style: const TextStyle(
                              color: _subtext, fontSize: 14),
                        ),
                      ],
                    ),
                  ),
                )
              else
                // ── Tenant list ──────────────────────────────────────────
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final t = tenants[index];
                        return _TenantCard(
                          tenant: t,
                          avatarColor: _avatarColor(index),
                          fmt: _fmt,
                        );
                      },
                      childCount: tenants.length,
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

// ── Search bar widget ─────────────────────────────────────────────────────────
class _SearchBar extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  const _SearchBar({required this.controller, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF5B4FE9).withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        decoration: InputDecoration(
          hintText: "Search by name, unit no, description…",
          hintStyle:
              const TextStyle(color: Color(0xFF8A8FA8), fontSize: 13),
          prefixIcon: const Icon(Icons.search_rounded,
              color: Color(0xFF5B4FE9), size: 20),
          suffixIcon: controller.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.close_rounded,
                      size: 18, color: Color(0xFF8A8FA8)),
                  onPressed: () {
                    controller.clear();
                    onChanged('');
                  },
                )
              : null,
          border: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      ),
    );
  }
}

// ── Summary chip ──────────────────────────────────────────────────────────────
class _Chip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _Chip(
      {required this.icon, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.10),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
                fontSize: 11, fontWeight: FontWeight.w700, color: color),
          ),
        ],
      ),
    );
  }
}

// ── Tenant card ───────────────────────────────────────────────────────────────
class _TenantCard extends StatelessWidget {
  final TenantUnit tenant;
  final Color avatarColor;
  final String Function(double) fmt;

  const _TenantCard({
    required this.tenant,
    required this.avatarColor,
    required this.fmt,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          // TODO: navigate to individual tenant detail screen
        },
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              // ── Avatar ────────────────────────────────────────────────
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: avatarColor.withOpacity(0.12),
                  shape: BoxShape.circle,
                  border: Border.all(
                      color: avatarColor.withOpacity(0.3), width: 1.5),
                ),
                child: Center(
                  child: Text(
                    tenant.initials,
                    style: TextStyle(
                      color: avatarColor,
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),

              // ── Main info ─────────────────────────────────────────────
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Name
                    Text(
                      tenant.fullName,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1A1A2E),
                      ),
                    ),
                    const SizedBox(height: 3),
                    // Unit description
                    Text(
                      tenant.description,
                      style: const TextStyle(
                          fontSize: 12, color: Color(0xFF8A8FA8)),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    // Tags row
                    Row(
                      children: [
                        // Unit number tag
                        _Tag(
                          icon: Icons.door_front_door_outlined,
                          label: "Unit ${tenant.houseNo}",
                          color: const Color(0xFF5B4FE9),
                        ),
                        const SizedBox(width: 6),
                        // Occupied badge
                        _Tag(
                          icon: Icons.circle,
                          label: "Occupied",
                          color: const Color(0xFF2ECC71),
                          iconSize: 7,
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // ── Rent + arrow ──────────────────────────────────────────
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    "UGX ${fmt(tenant.monthlyRent)}",
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF5B4FE9),
                    ),
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    "/ month",
                    style: TextStyle(fontSize: 10, color: Color(0xFF8A8FA8)),
                  ),
                  const SizedBox(height: 8),
                  const Icon(Icons.chevron_right_rounded,
                      color: Color(0xFF8A8FA8), size: 18),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Inline tag pill ───────────────────────────────────────────────────────────
class _Tag extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final double iconSize;

  const _Tag({
    required this.icon,
    required this.label,
    required this.color,
    this.iconSize = 11,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.09),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: iconSize, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
                fontSize: 10, fontWeight: FontWeight.w600, color: color),
          ),
        ],
      ),
    );
  }
}

// ── Error view ────────────────────────────────────────────────────────────────
class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.wifi_off_rounded,
                size: 64, color: Colors.red.withOpacity(0.5)),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.red, fontSize: 13),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text("Retry"),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF5B4FE9),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
