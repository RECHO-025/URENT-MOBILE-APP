import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;


class Tenant {
  final String id;
  final String firstname;
  final String middlename;
  final String lastname;
  final String email;
  final String contact;
  final String idNumber;
  final String nextOfKin;
  final String kinNo;

  Tenant({
    required this.id,
    required this.firstname,
    required this.middlename,
    required this.lastname,
    required this.email,
    required this.contact,
    required this.idNumber,
    required this.nextOfKin,
    required this.kinNo,
  });

  factory Tenant.fromJson(Map<String, dynamic> json) {
    return Tenant(
      id: json['id']?.toString() ?? '',
      firstname: json['firstname']?.toString() ?? '',
      middlename: json['middlename']?.toString() ?? '',
      lastname: json['lastname']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      contact: json['contact']?.toString() ?? '',
      idNumber: json['id_number']?.toString() ?? '',
      nextOfKin: json['nextkin']?.toString() ?? '',
      kinNo: json['kin_no']?.toString() ?? '',
    );
  }
}

class TenantsScreen extends StatefulWidget {
  final String shopId;

  const TenantsScreen({super.key, required this.shopId});

  @override
  State<TenantsScreen> createState() => _TenantsScreenState();
}

class _TenantsScreenState extends State<TenantsScreen> {
  // ── Brand colours ──────────────────────────────────────────
  static const Color _primary     = Color(0xFF357ABD);
  static const Color _primaryDark = Color(0xFF1E4F82);
  static const Color _accent      = Color(0xFF4FC3F7);
  static const Color _surface     = Color(0xFFF4F7FB);
  static const Color _cardBg      = Color(0xFFFFFFFF);
  static const Color _textPrimary = Color(0xFF1A2D45);
  static const Color _textMuted   = Color(0xFF6B7E94);
  static const Color _divider     = Color(0xFFE3EAF2);
  // ───────────────────────────────────────────────────────────

  late Future<List<Tenant>> tenants;

  // ── Search ─────────────────────────────────────────────────
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  // ───────────────────────────────────────────────────────────

  @override
  void initState() {
    super.initState();
    tenants = fetchTenants();
    _searchController.addListener(() {
      setState(() => _searchQuery = _searchController.text.toLowerCase().trim());
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<List<Tenant>> fetchTenants() async {
    try {
      final response = await http.get(
        Uri.parse(
          "http://192.168.1.145/house_rental5/api/tenants.php?shopid=${widget.shopId}",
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

      return dataList
          .map<Tenant>((e) => Tenant.fromJson(e))
          .toList();
    } catch (e) {
      throw Exception("Failed to load tenants: $e");
    }
  }

  Future<void> refresh() async {
    setState(() {
      tenants = fetchTenants();
    });
  }

  // ── Filter list by search query ─────────────────────────────
  List<Tenant> _filtered(List<Tenant> all) {
    if (_searchQuery.isEmpty) return all;
    return all.where((t) {
      return t.firstname.toLowerCase().contains(_searchQuery)
          || t.middlename.toLowerCase().contains(_searchQuery)
          || t.lastname.toLowerCase().contains(_searchQuery)
          || t.email.toLowerCase().contains(_searchQuery)
          || t.contact.toLowerCase().contains(_searchQuery)
          || t.idNumber.toLowerCase().contains(_searchQuery)
          || t.nextOfKin.toLowerCase().contains(_searchQuery);
    }).toList();
  }
  // ───────────────────────────────────────────────────────────

  // ── Avatar initials helper ──────────────────────────────────
  String _initials(Tenant t) {
    final f = t.firstname.isNotEmpty ? t.firstname[0] : '';
    final l = t.lastname.isNotEmpty  ? t.lastname[0]  : '';
    return (f + l).toUpperCase();
  }

  // ── Avatar gradient colours cycling ────────────────────────
  static const List<List<Color>> _avatarGradients = [
    [Color(0xFF357ABD), Color(0xFF4FC3F7)],
    [Color(0xFF1E4F82), Color(0xFF357ABD)],
    [Color(0xFF0D7377), Color(0xFF14A085)],
    [Color(0xFF2C3E7A), Color(0xFF4A6FBF)],
    [Color(0xFF1B6CA8), Color(0xFF4FC3F7)],
  ];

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
              "Tenants",
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.5,
              ),
            ),
            SizedBox(height: 2),
            Text(
              "Registered occupants",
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
        child: FutureBuilder<List<Tenant>>(
          future: tenants,
          builder: (context, snapshot) {

            // ── Loading ────────────────────────────────────────
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(
                  color: _primary,
                  strokeWidth: 2.5,
                ),
              );
            }

            // ── Error ──────────────────────────────────────────
            if (snapshot.hasError) {
              return Center(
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
                      Text(
                        "Connection Error",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: _textPrimary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        snapshot.error.toString(),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.red.shade400,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }

            final list = snapshot.data ?? <Tenant>[];
            final filtered = _filtered(list);

            // ── Empty ──────────────────────────────────────────
            if (list.isEmpty) {
              return Center(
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
                        Icons.people_outline_rounded,
                        size: 48,
                        color: _primary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      "No tenants found",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: _textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      "Tenants will appear here once added",
                      style: TextStyle(
                        fontSize: 13,
                        color: _textMuted,
                      ),
                    ),
                  ],
                ),
              );
            }

            // ── List ───────────────────────────────────────────
            return Column(
              children: [

                // ── Search bar ─────────────────────────────────
                Container(
                  color: _cardBg,
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                  child: TextField(
                    controller: _searchController,
                    style: const TextStyle(fontSize: 14, color: _textPrimary),
                    decoration: InputDecoration(
                      hintText: "Search by name, phone, email or ID...",
                      hintStyle: const TextStyle(
                        fontSize: 13,
                        color: _textMuted,
                      ),
                      prefixIcon: const Icon(
                        Icons.search_rounded,
                        color: _primary,
                        size: 20,
                      ),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(
                                Icons.close_rounded,
                                size: 18,
                                color: _textMuted,
                              ),
                              onPressed: () => _searchController.clear(),
                            )
                          : null,
                      filled: true,
                      fillColor: _surface,
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 10, horizontal: 16,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: _divider, width: 1,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: _primary, width: 1.5,
                        ),
                      ),
                    ),
                  ),
                ),

                // Count banner
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20, vertical: 12,
                  ),
                  decoration: const BoxDecoration(
                    color: _cardBg,
                    border: Border(
                      bottom: BorderSide(color: _divider, width: 1),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: _primary,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        _searchQuery.isEmpty
                            ? "${list.length} tenant${list.length != 1 ? 's' : ''} registered"
                            : "${filtered.length} of ${list.length} tenant${list.length != 1 ? 's' : ''} found",
                        style: const TextStyle(
                          fontSize: 13,
                          color: _textMuted,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),

                // ── No search results ──────────────────────────
                if (filtered.isEmpty)
                  Expanded(
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: _primary.withOpacity(0.07),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.search_off_rounded,
                              size: 40,
                              color: _primary,
                            ),
                          ),
                          const SizedBox(height: 14),
                          const Text(
                            "No results found",
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: _textPrimary,
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            "Try a different name, phone or ID",
                            style: TextStyle(
                              fontSize: 13,
                              color: _textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                // Cards
                if (filtered.isNotEmpty)
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final t = filtered[index];
                      final gradient =
                          _avatarGradients[index % _avatarGradients.length];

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
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [

                                  // ── Gradient avatar ────────────────
                                  Container(
                                    width: 52,
                                    height: 52,
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: gradient,
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                      ),
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: Center(
                                      child: Text(
                                        _initials(t),
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 18,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: 1,
                                        ),
                                      ),
                                    ),
                                  ),

                                  const SizedBox(width: 14),

                                  // ── Details ────────────────────────
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        // Full name
                                        Text(
                                          "${t.firstname} ${t.middlename.isNotEmpty ? '${t.middlename} ' : ''}${t.lastname}",
                                          style: const TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w700,
                                            color: _textPrimary,
                                            letterSpacing: 0.2,
                                          ),
                                        ),
                                        const SizedBox(height: 2),

                                        // Tenant ID badge
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8, vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: _primary.withOpacity(0.08),
                                            borderRadius: BorderRadius.circular(6),
                                          ),
                                          child: Text(
                                            "ID: ${t.idNumber}",
                                            style: const TextStyle(
                                              fontSize: 11,
                                              color: _primary,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),

                                        const SizedBox(height: 10),
                                        const Divider(
                                          height: 1,
                                          color: _divider,
                                        ),
                                        const SizedBox(height: 10),

                                        // Info rows
                                        _InfoRow(
                                          icon: Icons.email_outlined,
                                          label: t.email.isNotEmpty
                                              ? t.email
                                              : "—",
                                        ),
                                        const SizedBox(height: 6),
                                        _InfoRow(
                                          icon: Icons.phone_outlined,
                                          label: t.contact.isNotEmpty
                                              ? t.contact
                                              : "—",
                                        ),
                                        const SizedBox(height: 6),
                                        _InfoRow(
                                          icon: Icons.people_alt_outlined,
                                          label: t.nextOfKin.isNotEmpty
                                              ? "${t.nextOfKin}  ·  ${t.kinNo}"
                                              : "—",
                                          muted: true,
                                        ),
                                      ],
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
            );
          },
        ),
      ),
    );
  }
}

// ── Reusable info row widget ─────────────────────────────────────────────────
class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool muted;

  const _InfoRow({
    required this.icon,
    required this.label,
    this.muted = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 14,
          color: muted
              ? const Color(0xFF6B7E94)
              : const Color(0xFF357ABD),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              color: muted
                  ? const Color(0xFF6B7E94)
                  : const Color(0xFF1A2D45),
              fontWeight: FontWeight.w400,
              height: 1.3,
            ),
          ),
        ),
      ],
    );
  }
}
