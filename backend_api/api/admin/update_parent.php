<?php
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: POST, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type");
header("Content-Type: application/json");

if ($_SERVER['REQUEST_METHOD'] == 'OPTIONS') exit();

include '../config/db_connect.php';

$parent_id = $_POST['parent_id'] ?? '';
$full_name = $_POST['full_name'] ?? '';
$email = $_POST['email'] ?? '';
$phone = $_POST['phone'] ?? '';
$father_name = $_POST['father_name'] ?? '';
$mother_name = $_POST['mother_name'] ?? '';
$father_phone = $_POST['father_phone'] ?? '';
$mother_phone = $_POST['mother_phone'] ?? '';
$relation = $_POST['relation_with_student'] ?? '';

if ($parent_id == '' || $full_name == '' || $email == '' || $phone == '' || $father_name == '' || $father_phone == '' || $relation == '') {
    echo json_encode(["status" => "error", "message" => "Required fields missing"]);
    exit();
}

$getParent = mysqli_query($conn, "SELECT user_id FROM parents WHERE parent_id='$parent_id'");

if (mysqli_num_rows($getParent) == 0) {
    echo json_encode(["status" => "error", "message" => "Parent not found"]);
    exit();
}

$row = mysqli_fetch_assoc($getParent);
$user_id = $row['user_id'];

$updateUser = mysqli_query($conn,
    "UPDATE users SET full_name='$full_name', email='$email', phone='$phone'
     WHERE user_id='$user_id'"
);

$updateParent = mysqli_query($conn,
    "UPDATE parents SET
     father_name='$father_name',
     mother_name='$mother_name',
     father_phone='$father_phone',
     mother_phone='$mother_phone',
     relation_with_student='$relation'
     WHERE parent_id='$parent_id'"
);

if ($updateUser && $updateParent) {
    echo json_encode(["status" => "success", "message" => "Parent updated successfully"]);
} else {
    echo json_encode(["status" => "error", "message" => "Update failed"]);
}
?>