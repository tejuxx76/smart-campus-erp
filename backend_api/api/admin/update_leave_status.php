<?php

header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: POST, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type");
header("Content-Type: application/json");

if ($_SERVER['REQUEST_METHOD'] == 'OPTIONS') {
    exit();
}

include '../config/db_connect.php';

$leave_id = $_POST['leave_id'] ?? '';
$status = $_POST['status'] ?? '';

if ($leave_id == '' || $status == '') {
    echo json_encode([
        "status" => "error",
        "message" => "Leave ID and status required"
    ]);
    exit();
}

$sql = "UPDATE leave_requests SET status='$status' WHERE leave_id='$leave_id'";

if (mysqli_query($conn, $sql)) {
    echo json_encode([
        "status" => "success",
        "message" => "Leave status updated"
    ]);
} else {
    echo json_encode([
        "status" => "error",
        "message" => "Update failed"
    ]);
}

?>