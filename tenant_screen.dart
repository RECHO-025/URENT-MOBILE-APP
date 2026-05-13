import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

// ── Model ─────────────────────────────────────────────────────────────────────
class UnitTenant {
  final String houseId;       // houses.id
  final String houseCode;     // e.g. "BKT01"
  final int    houseStatus;   // 0 = vacant, 1 = occupied
  final int?   rentingId;     // house_renting.id  (null if vacant)
  final String? tenantId;     // house_renting.tenant_id
  final String? tenantName;   // tenants.name (joined in PHP)
  final String? tenantPhone;  // tenants.phone
  final String? dateIn;       // house_renting.date_in

  UnitTenant({
    required this.houseId,
    required this.houseCode,
    required this.houseStatus,
    this.rentingId,
    this.tenantId,
    this.tenantName,
    this.tenantPhone,
    this.dateIn,
  });

  factory UnitTenant.fromJson(Map<String, dynamic> j) => UnitTenant(
        houseId:     j['house_id']?.toString()    ?? '',
        houseCode:   j['house_code']?.toString()  ?? '',
        houseStatus: int.tryParse(j['house_status']?.toString() ?? '0') ?? 0,
        rentingId:   j['renting_id'] != null
            ? int.tryParse(j['renting_id'].toString())
            : null,
        tenantId:    j['tenant_id']?.toString(),
        tenantName:  j['tenant_name']?.toString(),
        tenantPhone: j['tenant_phone']?.toString(),
        dateIn:      j['date_in']?.toString(),
      );

  bool get isOccupied => houseStatus == 1;
}

class TenantOption {
  final String id;
  final String name;
  final String phone;

  TenantOption({required this.id, required this.name, required this.phone});

  factory TenantOption.fromJson(Map<String, dynamic> j) => TenantOption(
        id:    j['id']?.toString()    ?? '',
        name:  j['name']?.toString()  ?? '',
        phone: j['phone']?.toString() ?? '',
      );
}

// ── Screen ────────────────────────────────────────────────────────────────────
class TenantScreen extends StatefulWidget {
  final String shopId;
  final int    categoryId;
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
  // ── Design tokens (same as PropertyDetailScreen) ──────────────────────────
  static const _accent  = Color(0xFF5B4FE9);
  static const _bg      = Color(0xFFF7F8FA);
  static const _text    = Color(0xFF1A1A2E);
  static const _subtext = Color(0xFF8A8FA8);
  static const _green   = Color(0xFF2ECC71);
  static const _red     = Color(0xFFE74C3C);
  // ─────────────────────────────────────────────────────────────────────────

  static const String _baseUrl = "http://192.168.1.145/house_rental5/api";

  List<UnitTenant> _units     = [];
  bool             _loading   = true;
  String?          _error;

  @override
  void initState() {
    super.initState();
    _loadUnits();
  }

  // ── Fetch units with their current tenant (if any) ────────────────────────
  Future<void> _loadUnits() async {
    setState(() { _loading = true; _error = null; });
    try {
      final res = await http.get(Uri.parse(
        "$_baseUrl/unit_tenants.php"
        "?shopid=${widget.shopId}&category_id=${widget.categoryId}",
      ));
      if (res.statusCode != 200) throw Exception("Server error ${res.statusCode}");
      final List list = jsonDecode(res.body);
      setState(() {
        _units   = list.map((e) => UnitTenant.fromJson(e)).toList();
        _loading = false;
      });
    } catch (e) {
      setState(() { _error = e.toString(); _loading = false; });
    }
  }

  // ── Fetch available (unassigned) tenants for the dropdown ─────────────────
  Future<List<TenantOption>> _fetchAvailableTenants() async {
    final res = await http.get(Uri.parse(
      "$_baseUrl/available_tenants.php?shopid=${widget.shopId}",
    ));
    if (res.statusCode != 200) throw Exception("Failed to load tenants");
    final List list = jsonDecode(res.body);
    return list.map((e) => TenantOption.fromJson(e)).toList();
  }

  // ── Open edit bottom-sheet for a unit ─────────────────────────────────────
  void _openEditSheet(UnitTenant unit) async {
    List<TenantOption> available = [];
    bool fetching = true;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(builder: (ctx, setSheet) {
          // Kick off tenant fetch the first time
          if (fetching) {
            _fetchAvailableTenants().then((list) {
              setSheet(() { available = list; fetching = false; });
            }).catchError((_) {
              setSheet(() { fetching = false; });
            });
          }

          return _EditSheet(
            unit:          unit,
            available:     available,
            fetching:      fetching,
            shopId:        widget.shopId,
            baseUrl:       _baseUrl,
            accent:        _accent,
            green:         _green,
            red:           _red,
            onSaved:       () { Navigator.pop(ctx); _loadUnits(); },
          );
        });
      },
    );
  }

  // ── Build ─────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _accent,
        foregroundColor: Colors.white,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Tenants",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            Text(widget.categoryName,
                style: const TextStyle(fontSize: 11, color: Colors.white70)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadUnits,
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: _accent))
          : _error != null
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.error_outline, color: _red, size: 48),
                      const SizedBox(height: 12),
                      Text(_error!,
                          style: const TextStyle(color: _red),
                          textAlign: TextAlign.center),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _loadUnits,
                        style: ElevatedButton.styleFrom(
                            backgroundColor: _accent,
                            foregroundColor: Colors.white),
                        child: const Text("Retry"),
                      ),
                    ],
                  ),
                )
              : _units.isEmpty
                  ? const Center(
                      child: Text("No units found",
                          style: TextStyle(color: _subtext)))
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: _units.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (_, i) => _UnitCard(
                        unit:    _units[i],
                        accent:  _accent,
                        green:   _green,
                        red:     _red,
                        subtext: _subtext,
                        text:    _text,
                        onEdit:  () => _openEditSheet(_units[i]),
                      ),
                    ),
    );
  }
}

// ── Unit card ─────────────────────────────────────────────────────────────────
class _UnitCard extends StatelessWidget {
  final UnitTenant  unit;
  final Color       accent, green, red, subtext, text;
  final VoidCallback onEdit;

  const _UnitCard({
    required this.unit,
    required this.accent,
    required this.green,
    required this.red,
    required this.subtext,
    required this.text,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final occupied = unit.isOccupied;
    final statusColor = occupied ? green : red;
    final statusLabel = occupied ? "Occupied" : "Vacant";

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          )
        ],
      ),
      child: ListTile(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: accent.withOpacity(0.08),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(Icons.door_front_door_outlined, color: accent, size: 22),
        ),
        title: Row(
          children: [
            Text(unit.houseCode,
                style: TextStyle(
                    fontWeight: FontWeight.w700, fontSize: 14, color: text)),
            const SizedBox(width: 8),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: statusColor.withOpacity(0.12),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(statusLabel,
                  style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: statusColor)),
            ),
          ],
        ),
        subtitle: occupied
            ? Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(unit.tenantName ?? "—",
                        style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: text)),
                    if (unit.tenantPhone != null)
                      Text(unit.tenantPhone!,
                          style:
                              TextStyle(fontSize: 11, color: subtext)),
                    if (unit.dateIn != null)
                      Text("Since ${unit.dateIn}",
                          style:
                              TextStyle(fontSize: 11, color: subtext)),
                  ],
                ),
              )
            : Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text("No tenant assigned",
                    style: TextStyle(fontSize: 12, color: subtext)),
              ),
        trailing: IconButton(
          icon: Icon(Icons.edit_outlined, color: accent),
          onPressed: onEdit,
        ),
      ),
    );
  }
}

// ── Edit bottom-sheet ─────────────────────────────────────────────────────────
class _EditSheet extends StatefulWidget {
  final UnitTenant        unit;
  final List<TenantOption> available;
  final bool              fetching;
  final String            shopId;
  final String            baseUrl;
  final Color             accent, green, red;
  final VoidCallback      onSaved;

  const _EditSheet({
    required this.unit,
    required this.available,
    required this.fetching,
    required this.shopId,
    required this.baseUrl,
    required this.accent,
    required this.green,
    required this.red,
    required this.onSaved,
  });

  @override
  State<_EditSheet> createState() => _EditSheetState();
}

class _EditSheetState extends State<_EditSheet> {
  TenantOption? _selected;
  bool          _saving = false;
  String?       _saveError;

  // ── Assign tenant to unit ─────────────────────────────────────────────────
  Future<void> _assign() async {
    if (_selected == null) return;
    setState(() { _saving = true; _saveError = null; });
    try {
      final res = await http.post(
        Uri.parse("${widget.baseUrl}/assign_tenant.php"),
        body: {
          'shopid':    widget.shopId,
          'house_id':  widget.unit.houseId,
          'tenant_id': _selected!.id,
        },
      );
      final body = jsonDecode(res.body);
      if (res.statusCode == 200 && body['success'] == true) {
        widget.onSaved();
      } else {
        setState(() {
          _saveError = body['message']?.toString() ?? "Save failed";
          _saving = false;
        });
      }
    } catch (e) {
      setState(() { _saveError = e.toString(); _saving = false; });
    }
  }

  // ── Remove tenant from unit ───────────────────────────────────────────────
  Future<void> _remove() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Remove Tenant"),
        content: Text(
            "Remove ${widget.unit.tenantName ?? 'this tenant'} from ${widget.unit.houseCode}?"),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text("Cancel")),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child:
                  Text("Remove", style: TextStyle(color: widget.red))),
        ],
      ),
    );
    if (confirm != true) return;

    setState(() { _saving = true; _saveError = null; });
    try {
      final res = await http.post(
        Uri.parse("${widget.baseUrl}/remove_tenant.php"),
        body: {
          'shopid':     widget.shopId,
          'renting_id': widget.unit.rentingId.toString(),
          'house_id':   widget.unit.houseId,
        },
      );
      final body = jsonDecode(res.body);
      if (res.statusCode == 200 && body['success'] == true) {
        widget.onSaved();
      } else {
        setState(() {
          _saveError = body['message']?.toString() ?? "Remove failed";
          _saving = false;
        });
      }
    } catch (e) {
      setState(() { _saveError = e.toString(); _saving = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isOccupied = widget.unit.isOccupied;

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(
        left: 24, right: 24, top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Handle ────────────────────────────────────────
          Center(
            child: Container(
              width: 40, height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),

          // ── Title ─────────────────────────────────────────
          Text("Unit ${widget.unit.houseCode}",
              style: const TextStyle(
                  fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text(
            isOccupied
                ? "Currently: ${widget.unit.tenantName ?? '—'}"
                : "Status: Vacant",
            style: const TextStyle(fontSize: 13, color: Color(0xFF8A8FA8)),
          ),
          const SizedBox(height: 24),

          // ── Remove section (if occupied) ──────────────────
          if (isOccupied) ...[
            const Text("Current Tenant",
                style: TextStyle(
                    fontWeight: FontWeight.w700, fontSize: 13)),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF5F5),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: widget.red.withOpacity(0.2)),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: widget.red.withOpacity(0.1),
                    child: Text(
                      (widget.unit.tenantName ?? '?')
                          .substring(0, 1)
                          .toUpperCase(),
                      style: TextStyle(
                          color: widget.red, fontWeight: FontWeight.w700),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(widget.unit.tenantName ?? '—',
                            style: const TextStyle(
                                fontWeight: FontWeight.w600, fontSize: 14)),
                        if (widget.unit.tenantPhone != null)
                          Text(widget.unit.tenantPhone!,
                              style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF8A8FA8))),
                      ],
                    ),
                  ),
                  TextButton.icon(
                    onPressed: _saving ? null : _remove,
                    icon: Icon(Icons.person_remove_outlined,
                        color: widget.red, size: 18),
                    label: Text("Remove",
                        style: TextStyle(color: widget.red)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            const Divider(),
            const SizedBox(height: 16),
          ],

          // ── Assign section ────────────────────────────────
          Text(
            isOccupied ? "Reassign to Another Tenant" : "Assign a Tenant",
            style: const TextStyle(
                fontWeight: FontWeight.w700, fontSize: 13),
          ),
          const SizedBox(height: 10),

          widget.fetching
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: CircularProgressIndicator(),
                  ))
              : widget.available.isEmpty
                  ? const Text(
                      "No available tenants. Add tenants first.",
                      style: TextStyle(color: Color(0xFF8A8FA8)),
                    )
                  : DropdownButtonFormField<TenantOption>(
                      value: _selected,
                      hint: const Text("Select tenant"),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: const Color(0xFFF7F8FA),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide:
                              BorderSide(color: Colors.grey.shade200),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide:
                              BorderSide(color: Colors.grey.shade200),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 12),
                      ),
                      items: widget.available
                          .map((t) => DropdownMenuItem(
                                value: t,
                                child: Text("${t.name}  •  ${t.phone}",
                                    overflow: TextOverflow.ellipsis),
                              ))
                          .toList(),
                      onChanged: (v) => setState(() => _selected = v),
                    ),

          if (_saveError != null) ...[
            const SizedBox(height: 10),
            Text(_saveError!,
                style: TextStyle(color: widget.red, fontSize: 12)),
          ],

          const SizedBox(height: 20),

          // ── Save button ───────────────────────────────────
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed:
                  (_saving || _selected == null) ? null : _assign,
              style: ElevatedButton.styleFrom(
                backgroundColor: widget.accent,
                foregroundColor: Colors.white,
                disabledBackgroundColor: widget.accent.withOpacity(0.4),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              child: _saving
                  ? const SizedBox(
                      width: 20, height: 20,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white))
                  : const Text("Assign Tenant",
                      style: TextStyle(
                          fontSize: 15, fontWeight: FontWeight.w700)),
            ),
          ),
        ],
      ),
    );
  }
}
