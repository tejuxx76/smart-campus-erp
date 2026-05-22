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
$department = $_POST['department'] ?? '';
$employee_id = $_POST['employee_id'] ?? '';

if (
    $full_name == '' ||
    $email == '' ||
    $phone == '' ||
    $department == '' ||
    $employee_id == ''
) {
    echo json_encode([
        "status" => "error",
        "message" => "All fields required"
    ]);
    exit();
}

$check = mysqli_query($conn,
    "SELECT * FROM users WHERE email='$email'"
);

if (mysqli_num_rows($check) > 0) {

    echo json_encode([
        "status" => "error",
        "message" => "Email already exists"
    ]);

    exit();
}

$password = "123456";

$userSql = "
INSERT INTO users
(full_name, email, password, role, phone)

VALUES
('$full_name', '$email', '$password', 'teacher', '$phone')
";

if (mysqli_query($conn, $userSql)) {

    $user_id = mysqli_insert_id($conn);

    $teacherSql = "
    INSERT INTO teachers
    (user_id, employee_id, department)

    VALUES
    ('$user_id', '$employee_id', '$department')
    ";

    if (mysqli_query($conn, $teacherSql)) {

        echo json_encode([
            "status" => "success",
            "message" => "Teacher added successfully"
        ]);

    } else {

        echo json_encode([
            "status" => "error",
            "message" => "Teacher insert failed"
        ]);
    }

} else {

    echo json_encode([
        "status" => "error",
        "message" => "User insert failed"
    ]);
}

?>