<?php

header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: POST, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type");
header("Content-Type: application/json");

if ($_SERVER['REQUEST_METHOD'] == 'OPTIONS') {
    exit();
}

include '../config/db_connect.php';

$full_name = $_POST['full_name'] ?? '';
$email = $_POST['email'] ?? '';
$phone = $_POST['phone'] ?? '';
$class = $_POST['class'] ?? '';
$roll_no = $_POST['roll_no'] ?? '';

if ($full_name == '' || $email == '' || $phone == '' || $class == '' || $roll_no == '') {
    echo json_encode([
        "status" => "error",
        "message" => "All fields are required"
    ]);
    exit();
}

$default_password = "123456";
$role = "student";

$check = mysqli_query($conn, "SELECT * FROM users WHERE email='$email'");

if (mysqli_num_rows($check) > 0) {
    echo json_encode([
        "status" => "error",
        "message" => "Email already exists"
    ]);
    exit();
}

$user_sql = "INSERT INTO users(full_name, email, password, role, phone)
VALUES('$full_name', '$email', '$default_password', '$role', '$phone')";

if (mysqli_query($conn, $user_sql)) {
    $user_id = mysqli_insert_id($conn);

    $student_sql = "INSERT INTO students(user_id, roll_no, class)
    VALUES('$user_id', '$roll_no', '$class')";

    if (mysqli_query($conn, $student_sql)) {
        echo json_encode([
            "status" => "success",
            "message" => "Student added successfully"
        ]);
    } else {
        echo json_encode([
            "status" => "error",
            "message" => "Student details insert failed"
        ]);
    }
} else {
    echo json_encode([
        "status" => "error",
        "message" => "User insert failed"
    ]);
}

?>