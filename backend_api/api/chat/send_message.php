<?php

header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: POST, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type");
header("Content-Type: application/json");

if ($_SERVER['REQUEST_METHOD'] == 'OPTIONS') exit();

include '../config/db_connect.php';

$sender_id = $_POST['sender_id'] ?? '';
$receiver_id = $_POST['receiver_id'] ?? '';
$message = $_POST['message'] ?? '';

if ($sender_id == '' || $receiver_id == '' || $message == '') {
    echo json_encode([
        "status" => "error",
        "message" => "All fields required"
    ]);
    exit();
}

$sql = "INSERT INTO messages(sender_id, receiver_id, message)
        VALUES('$sender_id', '$receiver_id', '$message')";

if (mysqli_query($conn, $sql)) {
    echo json_encode([
        "status" => "success",
        "message" => "Message sent"
    ]);
} else {
    echo json_encode([
        "status" => "error",
        "message" => "Message failed"
    ]);
}

?>