<?php

header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json");

include '../config/db_connect.php';

$user_id = $_GET['user_id'] ?? '';

if ($user_id == '') {
    echo json_encode([
        "status" => "error",
        "message" => "User ID required"
    ]);
    exit();
}

$sql = "
SELECT
    results.exam_name,
    results.marks_obtained,
    results.total_marks,
    results.grade,
    results.result_date,
    subjects.subject_name,
    student_user.full_name AS student_name
FROM parents
INNER JOIN students
ON students.parent_id = parents.parent_id
INNER JOIN users AS student_user
ON students.user_id = student_user.user_id
INNER JOIN results
ON results.student_id = students.student_id
INNER JOIN subjects
ON results.subject_id = subjects.subject_id
WHERE parents.user_id = '$user_id'
ORDER BY results.result_id DESC
";

$result = mysqli_query($conn, $sql);

$data = [];

while ($row = mysqli_fetch_assoc($result)) {
    $data[] = $row;
}

echo json_encode([
    "status" => "success",
    "results" => $data
]);

?>