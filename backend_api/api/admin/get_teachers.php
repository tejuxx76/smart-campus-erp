<?php

header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json");

include '../config/db_connect.php';

$sql = "
SELECT
    teachers.teacher_id,
    teachers.employee_id,
    teachers.department,
    users.full_name,
    users.email,
    users.phone
FROM teachers
INNER JOIN users
ON teachers.user_id = users.user_id
ORDER BY teachers.teacher_id DESC
";

$result = mysqli_query($conn, $sql);

$teachers = [];

while ($row = mysqli_fetch_assoc($result)) {
    $teachers[] = $row;
}

echo json_encode([
    "status" => "success",
    "teachers" => $teachers
]);

?>