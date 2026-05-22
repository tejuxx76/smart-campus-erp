<?php

header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json");

include '../config/db_connect.php';

$sql = "
SELECT
    leave_requests.leave_id,
    leave_requests.leave_type,
    leave_requests.from_date,
    leave_requests.to_date,
    leave_requests.reason,
    leave_requests.status,
    leave_requests.created_at,

    users.full_name,
    users.email,
    users.role

FROM leave_requests

INNER JOIN users
ON leave_requests.user_id = users.user_id

ORDER BY leave_requests.leave_id DESC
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