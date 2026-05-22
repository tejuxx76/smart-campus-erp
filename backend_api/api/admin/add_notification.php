<?php
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: POST, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type");
header("Content-Type: application/json");

if ($_SERVER['REQUEST_METHOD'] == 'OPTIONS') exit();

include '../config/db_connect.php';

$title = $_POST['title'] ?? '';
$message = $_POST['message'] ?? '';
$target_role = $_POST['target_role'] ?? '';

if ($title == '' || $message == '' || $target_role == '') {
    echo json_encode(["status" => "error", "message" => "All fields required"]);
    exit();
}

$sql = "INSERT INTO notifications(title, message, target_role)
VALUES('$title', '$message', '$target_role')";

if (mysqli_query($conn, $sql)) {
    echo json_encode(["status" => "success", "message" => "Notification sent"]);
} else {
    echo json_encode(["status" => "error", "message" => "Notification failed"]);
}
?>