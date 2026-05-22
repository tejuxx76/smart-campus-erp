<?php

header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: POST, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type");
header("Content-Type: application/json");

if ($_SERVER['REQUEST_METHOD'] == 'OPTIONS') {
    exit();
}

include '../config/db_connect.php';

$student_id = $_POST['student_id'] ?? '';

if ($student_id == '') {
    echo json_encode([
        "status" => "error",
        "message" => "Student ID required"
    ]);
    exit();
}

$getUser = mysqli_query($conn, "SELECT user_id FROM students WHERE student_id='$student_id'");

if (mysqli_num_rows($getUser) == 0) {
    echo json_encode([
        "status" => "error",
        "message" => "Student not found"
    ]);
    exit();
}

$row = mysqli_fetch_assoc($getUser);
$user_id = $row['user_id'];

$deleteUser = mysqli_query($conn, "DELETE FROM users WHERE user_id='$user_id'");

if ($deleteUser) {
    echo json_encode([
        "status" => "success",
        "message" => "Student deleted successfully"
    ]);
} else {
    echo json_encode([
        "status" => "error",
        "message" => "Delete failed"
    ]);
}

?>