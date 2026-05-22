<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json");

include '../config/db_connect.php';

$sql = "
SELECT
    staff.staff_id,
    staff.employee_id,
    staff.department,
    staff.designation,
    users.full_name,
    users.email,
    users.phone
FROM staff
INNER JOIN users
ON staff.user_id = users.user_id
ORDER BY staff.staff_id DESC
";

$result = mysqli_query($conn, $sql);
$staff = [];

while ($row = mysqli_fetch_assoc($result)) {
    $staff[] = $row;
}

echo json_encode([
    "status" => "success",
    "staff" => $staff
]);
?>