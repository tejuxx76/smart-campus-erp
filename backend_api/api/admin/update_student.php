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
$full_name = $_POST['full_name'] ?? '';
$email = $_POST['email'] ?? '';
$phone = $_POST['phone'] ?? '';
$class = $_POST['class'] ?? '';
$roll_no = $_POST['roll_no'] ?? '';

if ($student_id == '' || $full_name == '' || $email == '' || $phone == '' || $class == '' || $roll_no == '') {
    echo json_encode([
        "status" => "error",
        "message" => "All fields are required"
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

$updateUser = mysqli_query(
    $conn,
    "UPDATE users 
     SET full_name='$full_name', email='$email', phone='$phone'
     WHERE user_id='$user_id'"
);

$updateStudent = mysqli_query(
    $conn,
    "UPDATE students 
     SET class='$class', roll_no='$roll_no'
     WHERE student_id='$student_id'"
);

if ($updateUser && $updateStudent) {
    echo json_encode([
        "status" => "success",
        "message" => "Student updated successfully"
    ]);
} else {
    echo json_encode([
        "status" => "error",
        "message" => "Update failed"
    ]);
}

?>