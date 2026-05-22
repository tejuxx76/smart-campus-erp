<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json");

include '../config/db_connect.php';

$sql = "
SELECT
    parents.parent_id,
    parents.father_name,
    parents.mother_name,
    parents.father_phone,
    parents.mother_phone,
    parents.relation_with_student,
    users.full_name,
    users.email,
    users.phone
FROM parents
INNER JOIN users
ON parents.user_id = users.user_id
ORDER BY parents.parent_id DESC
";

$result = mysqli_query($conn, $sql);
$parents = [];

while ($row = mysqli_fetch_assoc($result)) {
    $parents[] = $row;
}

echo json_encode([
    "status" => "success",
    "parents" => $parents
]);
?>