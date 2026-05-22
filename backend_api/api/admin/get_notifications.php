<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json");

include '../config/db_connect.php';

$role = $_GET['role'] ?? '';

if ($role == '') {
    echo json_encode(["status" => "error", "message" => "Role required"]);
    exit();
}

$sql = "
SELECT *
FROM notifications
WHERE target_role='$role' OR target_role='all'
ORDER BY notification_id DESC
";

$result = mysqli_query($conn, $sql);

$notifications = [];

while ($row = mysqli_fetch_assoc($result)) {
    $notifications[] = $row;
}

echo json_encode([
    "status" => "success",
    "notifications" => $notifications
]);
?>