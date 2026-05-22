<?php

header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json");

include '../config/db_connect.php';

$sql = "
SELECT
    students.student_id,
    students.roll_no,
    students.class,
    users.full_name,
    users.email,
    users.phone
FROM students
INNER JOIN users
ON students.user_id = users.user_id
ORDER BY students.student_id DESC
";

$result = mysqli_query($conn, $sql);

$students = [];

while ($row = mysqli_fetch_assoc($result)) {
    $students[] = $row;
}

echo json_encode([
    "status" => "success",
    "students" => $students
]);

?>