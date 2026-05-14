<?php
/**
 * tenants_by_category.php
 * Returns all occupied units (status = 1) with their tenant details
 * for a given shopid + category_id.
 *
 * Query params:
 *   ?shopid=<landlord_id>&category_id=<id>
 *
 * Response: JSON array of tenant-unit objects, or {"error": "..."} on failure.
 */

header("Content-Type: application/json");
header("Access-Control-Allow-Origin: *");

require "collect_data.php";


// ── Validate inputs ────────────────────────────────────────────────────────
$shopid      = isset($_GET['shopid'])      ? trim($_GET['shopid'])           : null;
$category_id = isset($_GET['category_id']) ? intval($_GET['category_id'])    : null;

if (!$shopid || !$category_id) {
    http_response_code(400);
    echo json_encode(["error" => "shopid and category_id are required"]);
    exit;
}

// ── Main query ─────────────────────────────────────────────────────────────
// Joins:
//   houses           – the unit (house_no, description, status, category_id)
//   house_renting    – links a unit to a tenant for this shop
//   tenants          – tenant personal details
//   house_data       – current month's rent/price for the unit
//
// Filter: occupied units only (houses.status = 1)

$currentMonth = date('F');   // e.g. "May"
$currentYear  = date('Y');   // e.g. "2025"

$sql = "
    SELECT
        h.house_no,
        h.description,
        h.status,
        t.id          AS tenant_id,
        t.firstname,
        t.middlename,
        t.lastname,
        t.contact,
        t.email,
        c.name        AS category,
        IFNULL(hd.price, 0) AS monthly_rent
    FROM houses h
    INNER JOIN house_renting  hr ON hr.shopid    = h.shopid
                                 AND hr.house_id  = h.house_no
    INNER JOIN tenants        t  ON t.shopid      = hr.shopid
                                 AND t.id         = hr.tenant_id
    LEFT  JOIN categories     c  ON c.shopid      = h.shopid
                                 AND c.id         = h.category_id
    LEFT  JOIN house_data     hd ON hd.shopid     = h.shopid
                                 AND hd.house_id  = h.house_no
                                 AND hd.month     = ?
                                 AND hd.year      = ?
    WHERE h.shopid      = ?
      AND h.category_id = ?
      AND h.status      = 1
    ORDER BY h.house_no ASC
";

$stmt = $conn->prepare($sql);

if (!$stmt) {
    http_response_code(500);
    echo json_encode(["error" => "Query prepare failed: " . $conn->error]);
    exit;
}

// Bind: month (s), year (s), shopid (s), category_id (i)
$stmt->bind_param("sssi", $currentMonth, $currentYear, $shopid, $category_id);
$stmt->execute();

$result = $stmt->get_result();

if (!$result) {
    http_response_code(500);
    echo json_encode(["error" => "Query failed: " . $conn->error]);
    exit;
}

// ── Build output array ─────────────────────────────────────────────────────
$tenants = [];
while ($row = $result->fetch_assoc()) {
    $tenants[] = [
        "house_no"     => $row['house_no'],
        "description"  => $row['description'],
        "tenant_id"    => $row['tenant_id'],
        "firstname"    => $row['firstname'],
        "middlename"   => $row['middlename'] ?? '',
        "lastname"     => $row['lastname'],
        "contact"        => $row['contact']  ?? '',
        "email"        => $row['email']  ?? '',
        "category"     => $row['category'] ?? '',
        "monthly_rent" => (float) $row['monthly_rent'],
    ];
}

$stmt->close();

echo json_encode($tenants);
