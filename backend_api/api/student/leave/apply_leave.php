<?php

header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: POST, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type");
header("Content-Type: application/json");

if ($_SERVER['REQUEST_METHOD'] == 'OPTIONS') {
    exit();
}

include '../../config/db_connect.php';

$user_id = $_POST['user_id'] ?? '';
$leave_type = $_POST['leave_type'] ?? '';
$from_date = $_POST['from_date'] ?? '';
$to_date = $_POST['to_date'] ?? '';
$reason = $_POST['reason'] ?? '';

if ($user_id == '' || $leave_type == '' || $from_date == '' || $to_date == '' || $reason == '') {
    echo json_encode([
        "status" => "error",
        "message" => "All fields required"
    ]);
    exit();
}

$sql = "
INSERT INTO leave_requests
(user_id, leave_type, from_date, to_date, reason, status)
VALUES
('$user_id', '$leave_type', '$from_date', '$to_date', '$reason', 'Pending')
";

if (mysqli_query($conn, $sql)) {
    echo json_encode([
        "status" => "success",
        "message" => "Leave request submitted"
    ]);
} else {
    echo json_encode([
        "status" => "error",
        "message" => "Leave request failed"
    ]);
}

?>