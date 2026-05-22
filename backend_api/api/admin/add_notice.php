<?php

header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: POST, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type");
header("Content-Type: application/json");

if ($_SERVER['REQUEST_METHOD'] == 'OPTIONS') {
    exit();
}

include '../config/db_connect.php';

$title = $_POST['title'] ?? '';
$description = $_POST['description'] ?? '';
$notice_date = $_POST['notice_date'] ?? '';

if ($title == '' || $description == '' || $notice_date == '') {

    echo json_encode([
        "status" => "error",
        "message" => "All fields required"
    ]);

    exit();
}

$sql = "
INSERT INTO notices
(title, description, notice_date)

VALUES
('$title', '$description', '$notice_date')
";

if (mysqli_query($conn, $sql)) {

    echo json_encode([
        "status" => "success",
        "message" => "Notice added successfully"
    ]);

} else {

    echo json_encode([
        "status" => "error",
        "message" => "Insert failed"
    ]);
}

?>