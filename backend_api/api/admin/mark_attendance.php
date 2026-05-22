<?php

header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: POST, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type");
header("Content-Type: application/json");

if ($_SERVER['REQUEST_METHOD'] == 'OPTIONS') exit();

include '../config/db_connect.php';

$student_id = $_POST['student_id'] ?? '';
$attendance_date = $_POST['attendance_date'] ?? '';
$status = $_POST['status'] ?? '';
$remarks = $_POST['remarks'] ?? '';

if ($student_id == '' || $attendance_date == '' || $status == '') {

    echo json_encode([
        "status" => "error",
        "message" => "Required fields missing"
    ]);

    exit();
}

$check = mysqli_query(
    $conn,
    "SELECT * FROM attendance
     WHERE student_id='$student_id'
     AND attendance_date='$attendance_date'"
);

if (mysqli_num_rows($check) > 0) {

    echo json_encode([
        "status" => "error",
        "message" => "Attendance already marked"
    ]);

    exit();
}

$sql = "INSERT INTO attendance(
student_id,
attendance_date,
status,
remarks
)

VALUES(
'$student_id',
'$attendance_date',
'$status',
'$remarks'
)";

if (mysqli_query($conn, $sql)) {

    echo json_encode([
        "status" => "success",
        "message" => "Attendance marked successfully"
    ]);

} else {

    echo json_encode([
        "status" => "error",
        "message" => "Attendance failed"
    ]);
}
?>