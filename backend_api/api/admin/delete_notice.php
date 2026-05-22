<?php

header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: POST, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type");
header("Content-Type: application/json");

if ($_SERVER['REQUEST_METHOD'] == 'OPTIONS') {
    exit();
}

include '../config/db_connect.php';

$notice_id = $_POST['notice_id'] ?? '';

if ($notice_id == '') {

    echo json_encode([
        "status" => "error",
        "message" => "Notice ID required"
    ]);

    exit();
}

$sql = "DELETE FROM notices WHERE notice_id='$notice_id'";

if (mysqli_query($conn, $sql)) {

    echo json_encode([
        "status" => "success",
        "message" => "Notice deleted successfully"
    ]);

} else {

    echo json_encode([
        "status" => "error",
        "message" => "Delete failed"
    ]);
}

?>