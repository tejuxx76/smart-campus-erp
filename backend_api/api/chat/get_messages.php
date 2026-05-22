<?php

header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json");

include '../config/db_connect.php';

$user_id = $_GET['user_id'] ?? '';
$receiver_id = $_GET['receiver_id'] ?? '';

if ($user_id == '' || $receiver_id == '') {
    echo json_encode([
        "status" => "error",
        "message" => "User ID and Receiver ID required"
    ]);
    exit();
}

$sql = "
SELECT
    messages.message_id,
    messages.sender_id,
    messages.receiver_id,
    messages.message,
    messages.created_at,
    sender.full_name AS sender_name,
    receiver.full_name AS receiver_name
FROM messages
INNER JOIN users AS sender ON messages.sender_id = sender.user_id
INNER JOIN users AS receiver ON messages.receiver_id = receiver.user_id
WHERE
    (messages.sender_id = '$user_id' AND messages.receiver_id = '$receiver_id')
    OR
    (messages.sender_id = '$receiver_id' AND messages.receiver_id = '$user_id')
ORDER BY messages.message_id ASC
";

$result = mysqli_query($conn, $sql);

$messages = [];

while ($row = mysqli_fetch_assoc($result)) {
    $messages[] = $row;
}

echo json_encode([
    "status" => "success",
    "messages" => $messages
]);

?>