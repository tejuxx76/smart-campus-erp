<?php

header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json");

include '../config/db_connect.php';

$sql = "
SELECT
    results.result_id,
    results.exam_name,
    results.marks_obtained,
    results.total_marks,
    results.grade,
    results.remarks,
    results.result_date,

    students.roll_no,
    students.class,

    users.full_name AS student_name,

    subjects.subject_name

FROM results

INNER JOIN students
ON results.student_id = students.student_id

INNER JOIN users
ON students.user_id = users.user_id

INNER JOIN subjects
ON results.subject_id = subjects.subject_id

ORDER BY results.result_id DESC
";

$result = mysqli_query($conn, $sql);

$results = [];

while ($row = mysqli_fetch_assoc($result)) {
    $results[] = $row;
}

echo json_encode([
    "status" => "success",
    "results" => $results
]);

?>