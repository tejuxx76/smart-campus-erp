<?php
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: POST, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type");
header("Content-Type: application/json");

if ($_SERVER['REQUEST_METHOD'] == 'OPTIONS') exit();

include '../config/db_connect.php';

$notification_id = $_POST['notification_id'] ?? '';

if ($notification_id == '') {
    echo json_encode(["status" => "error", "message" => "Notification ID required"]);
    exit();
}

$sql = "DELETE FROM notifications WHERE notification_id='$notification_id'";

if (mysqli_query($conn, $sql)) {
    echo json_encode(["status" => "success", "message" => "Notification deleted"]);
} else {
    echo json_encode(["status" => "error", "message" => "Delete failed"]);
}
?>