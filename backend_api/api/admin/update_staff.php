<?php

header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: POST, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type");
header("Content-Type: application/json");

if ($_SERVER['REQUEST_METHOD'] == 'OPTIONS') {
    exit();
}

include '../config/db_connect.php';

$staff_id = $_POST['staff_id'] ?? '';
$full_name = $_POST['full_name'] ?? '';
$email = $_POST['email'] ?? '';
$phone = $_POST['phone'] ?? '';
$employee_id = $_POST['employee_id'] ?? '';
$department = $_POST['department'] ?? '';
$designation = $_POST['designation'] ?? '';

if ($staff_id == '' || $full_name == '' || $email == '' || $phone == '' || $employee_id == '' || $department == '' || $designation == '') {
    echo json_encode(["status" => "error", "message" => "All fields required"]);
    exit();
}

$getStaff = mysqli_query($conn, "SELECT user_id FROM staff WHERE staff_id='$staff_id'");

if (mysqli_num_rows($getStaff) == 0) {
    echo json_encode(["status" => "error", "message" => "Staff not found"]);
    exit();
}

$row = mysqli_fetch_assoc($getStaff);
$user_id = $row['user_id'];

$updateUser = mysqli_query($conn,
    "UPDATE users SET full_name='$full_name', email='$email', phone='$phone'
     WHERE user_id='$user_id'"
);

$updateStaff = mysqli_query($conn,
    "UPDATE staff SET employee_id='$employee_id', department='$department', designation='$designation'
     WHERE staff_id='$staff_id'"
);

if ($updateUser && $updateStaff) {
    echo json_encode(["status" => "success", "message" => "Staff updated successfully"]);
} else {
    echo json_encode(["status" => "error", "message" => "Update failed"]);
}

?>