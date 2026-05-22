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
$full_name = $_POST['full_name'] ?? '';
$email = $_POST['email'] ?? '';
$phone = $_POST['phone'] ?? '';
$department = $_POST['department'] ?? '';
$employee_id = $_POST['employee_id'] ?? '';

if (
    $teacher_id == '' ||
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

$updateUser = mysqli_query(
    $conn,
    "UPDATE users
     SET
     full_name='$full_name',
     email='$email',
     phone='$phone'
     WHERE user_id='$user_id'"
);

$updateTeacher = mysqli_query(
    $conn,
    "UPDATE teachers
     SET
     employee_id='$employee_id',
     department='$department'
     WHERE teacher_id='$teacher_id'"
);

if ($updateUser && $updateTeacher) {

    echo json_encode([
        "status" => "success",
        "message" => "Teacher updated successfully"
    ]);

} else {

    echo json_encode([
        "status" => "error",
        "message" => "Update failed"
    ]);
}

?>