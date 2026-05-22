<?php
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: POST, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type");
header("Content-Type: application/json");

if ($_SERVER['REQUEST_METHOD'] == 'OPTIONS') exit();

include '../config/db_connect.php';

$parent_id = $_POST['parent_id'] ?? '';

if ($parent_id == '') {
    echo json_encode(["status" => "error", "message" => "Parent ID required"]);
    exit();
}

$getParent = mysqli_query($conn, "SELECT user_id FROM parents WHERE parent_id='$parent_id'");

if (mysqli_num_rows($getParent) == 0) {
    echo json_encode(["status" => "error", "message" => "Parent not found"]);
    exit();
}

$row = mysqli_fetch_assoc($getParent);
$user_id = $row['user_id'];

$deleteUser = mysqli_query($conn, "DELETE FROM users WHERE user_id='$user_id'");

if ($deleteUser) {
    echo json_encode(["status" => "success", "message" => "Parent deleted successfully"]);
} else {
    echo json_encode(["status" => "error", "message" => "Delete failed"]);
}
?>