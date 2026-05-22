<?php

header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json");

include '../config/db_connect.php';

$sql = "
SELECT *
FROM notices
ORDER BY notice_id DESC
";

$result = mysqli_query($conn, $sql);

$notices = [];

while ($row = mysqli_fetch_assoc($result)) {
    $notices[] = $row;
}

echo json_encode([
    "status" => "success",
    "notices" => $notices
]);

?>