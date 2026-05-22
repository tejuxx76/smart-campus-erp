<?php

header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json");

include '../../config/db_connect.php';

$user_id = $_GET['user_id'] ?? '';

if ($user_id == '') {
    echo json_encode([
        "status" => "error",
        "message" => "User ID required"
    ]);
    exit();
}

$sql = "
SELECT *
FROM leave_requests
WHERE user_id='$user_id'
ORDER BY leave_id DESC
";

$result = mysqli_query($conn, $sql);

$leaves = [];

while ($row = mysqli_fetch_assoc($result)) {
    $leaves[] = $row;
}

echo json_encode([
    "status" => "success",
    "leaves" => $leaves
]);

?>