<?php

header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json");

include '../config/db_connect.php';

$sql = "
SELECT
subjects.*,
users.full_name AS teacher_name

FROM subjects

LEFT JOIN teachers
ON subjects.teacher_id = teachers.teacher_id

LEFT JOIN users
ON teachers.user_id = users.user_id

ORDER BY subject_id DESC
";

$result = mysqli_query($conn, $sql);

$subjects = [];

while ($row = mysqli_fetch_assoc($result)) {

    $subjects[] = $row;
}

echo json_encode([
    "status" => "success",
    "subjects" => $subjects
]);
?>