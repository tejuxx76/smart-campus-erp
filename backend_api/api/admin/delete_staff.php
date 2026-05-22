<?php

header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: POST, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type");
header("Content-Type: application/json");

if ($_SERVER['REQUEST_METHOD'] == 'OPTIONS') {
    exit();
}

include '../config/db_connect.php';

$staff_id = $_POST['staff_id'] ?? '';

if ($staff_id == '') {
    echo json_encode(["status" => "error", "message" => "Staff ID required"]);
    exit();
}

$getStaff = mysqli_query($conn, "SELECT user_id FROM staff WHERE staff_id='$staff_id'");

if (mysqli_num_rows($getStaff) == 0) {
    echo json_encode(["status" => "error", "message" => "Staff not found"]);
    exit();
}

$row = mysqli_fetch_assoc($getStaff);
$user_id = $row['user_id'];

$deleteUser = mysqli_query($conn, "DELETE FROM users WHERE user_id='$user_id'");

if ($deleteUser) {
    echo json_encode(["status" => "success", "message" => "Staff deleted successfully"]);
} else {
    echo json_encode(["status" => "error", "message" => "Delete failed"]);
}

?>