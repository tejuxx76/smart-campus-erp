<?php
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: POST, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type");
header("Content-Type: application/json");

if ($_SERVER['REQUEST_METHOD'] == 'OPTIONS') exit();

include '../config/db_connect.php';

$fee_id = $_POST['fee_id'] ?? '';

if ($fee_id == '') {
    echo json_encode(["status" => "error", "message" => "Fee ID required"]);
    exit();
}

$sql = "DELETE FROM fees WHERE fee_id='$fee_id'";

if (mysqli_query($conn, $sql)) {
    echo json_encode(["status" => "success", "message" => "Fee deleted successfully"]);
} else {
    echo json_encode(["status" => "error", "message" => "Fee delete failed"]);
}
?>