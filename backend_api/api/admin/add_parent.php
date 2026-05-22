<?php
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: POST, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type");
header("Content-Type: application/json");

if ($_SERVER['REQUEST_METHOD'] == 'OPTIONS') exit();

include '../config/db_connect.php';

$full_name = $_POST['full_name'] ?? '';
$email = $_POST['email'] ?? '';
$phone = $_POST['phone'] ?? '';
$father_name = $_POST['father_name'] ?? '';
$mother_name = $_POST['mother_name'] ?? '';
$father_phone = $_POST['father_phone'] ?? '';
$mother_phone = $_POST['mother_phone'] ?? '';
$relation = $_POST['relation_with_student'] ?? '';

if ($full_name == '' || $email == '' || $phone == '' || $father_name == '' || $father_phone == '' || $relation == '') {
    echo json_encode(["status" => "error", "message" => "Required fields missing"]);
    exit();
}

$check = mysqli_query($conn, "SELECT * FROM users WHERE email='$email'");

if (mysqli_num_rows($check) > 0) {
    echo json_encode(["status" => "error", "message" => "Email already exists"]);
    exit();
}

$password = "123456";

$userSql = "INSERT INTO users(full_name, email, password, role, phone)
VALUES('$full_name', '$email', '$password', 'parent', '$phone')";

if (mysqli_query($conn, $userSql)) {
    $user_id = mysqli_insert_id($conn);

    $parentSql = "INSERT INTO parents
    (user_id, father_name, mother_name, father_phone, mother_phone, relation_with_student)
    VALUES
    ('$user_id', '$father_name', '$mother_name', '$father_phone', '$mother_phone', '$relation')";

    if (mysqli_query($conn, $parentSql)) {
        echo json_encode(["status" => "success", "message" => "Parent added successfully"]);
    } else {
        echo json_encode(["status" => "error", "message" => "Parent insert failed"]);
    }
} else {
    echo json_encode(["status" => "error", "message" => "User insert failed"]);
}
?>