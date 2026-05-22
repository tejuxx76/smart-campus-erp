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
    attendance.attendance_id,
    attendance.attendance_date,
    attendance.period_no,
    attendance.status,
    attendance.remarks,

    students.roll_no,
    students.class,

    student_user.full_name AS student_name,

    subjects.subject_name,

    teacher_user.full_name AS teacher_name

FROM parents

INNER JOIN students
ON students.parent_id = parents.parent_id

INNER JOIN users AS student_user
ON students.user_id = student_user.user_id

INNER JOIN attendance
ON attendance.student_id = students.student_id

LEFT JOIN subjects
ON attendance.subject_id = subjects.subject_id

INNER JOIN teachers
ON attendance.teacher_id = teachers.teacher_id

INNER JOIN users AS teacher_user
ON teachers.user_id = teacher_user.user_id

WHERE parents.user_id = '$user_id'

ORDER BY attendance.attendance_date DESC
";

$result = mysqli_query($conn, $sql);

$data = [];

while ($row = mysqli_fetch_assoc($result)) {
    $data[] = $row;
}

echo json_encode([
    "status" => "success",
    "attendance" => $data
]);

?>