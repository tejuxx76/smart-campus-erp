<?php

header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: POST, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type");
header("Content-Type: application/json");

if ($_SERVER['REQUEST_METHOD'] == 'OPTIONS') exit();

include '../config/db_connect.php';

$attendance_id = $_POST['attendance_id'] ?? '';

if ($attendance_id == '') {

    echo json_encode([
        "status" => "error",
        "message" => "Attendance ID required"
    ]);

    exit();
}

$sql = "
DELETE FROM attendance
WHERE attendance_id='$attendance_id'
";

if (mysqli_query($conn, $sql)) {

    echo json_encode([
        "status" => "success",
        "message" => "Attendance deleted successfully"
    ]);

} else {

    echo json_encode([
        "status" => "error",
        "message" => "Delete failed"
    ]);
}
?>