<?php

header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: POST, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type");
header("Content-Type: application/json");

if ($_SERVER['REQUEST_METHOD'] == 'OPTIONS') exit();

include '../config/db_connect.php';

$attendance_id = $_POST['attendance_id'] ?? '';
$status = $_POST['status'] ?? '';
$remarks = $_POST['remarks'] ?? '';

if ($attendance_id == '' || $status == '') {

    echo json_encode([
        "status" => "error",
        "message" => "Required fields missing"
    ]);

    exit();
}

$sql = "
UPDATE attendance
SET
status='$status',
remarks='$remarks'
WHERE attendance_id='$attendance_id'
";

if (mysqli_query($conn, $sql)) {

    echo json_encode([
        "status" => "success",
        "message" => "Attendance updated successfully"
    ]);

} else {

    echo json_encode([
        "status" => "error",
        "message" => "Update failed"
    ]);
}
?>