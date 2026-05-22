<?php

header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: POST, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type");
header("Content-Type: application/json");

if ($_SERVER['REQUEST_METHOD'] == 'OPTIONS') {
    exit();
}

include '../config/db_connect.php';

$teacher_id = $_POST['teacher_id'] ?? '';

if ($teacher_id == '') {

    echo json_encode([
        "status" => "error",
        "message" => "Teacher ID required"
    ]);

    exit();
}

$getTeacher = mysqli_query(
    $conn,
    "SELECT user_id FROM teachers WHERE teacher_id='$teacher_id'"
);

if (mysqli_num_rows($getTeacher) == 0) {

    echo json_encode([
        "status" => "error",
        "message" => "Teacher not found"
    ]);

    exit();
}

$row = mysqli_fetch_assoc($getTeacher);

$user_id = $row['user_id'];

$deleteUser = mysqli_query(
    $conn,
    "DELETE FROM users WHERE user_id='$user_id'"
);

if ($deleteUser) {

    echo json_encode([
        "status" => "success",
        "message" => "Teacher deleted successfully"
    ]);

} else {

    echo json_encode([
        "status" => "error",
        "message" => "Delete failed"
    ]);
}

?>