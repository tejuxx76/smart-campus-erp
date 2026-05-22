<?php

header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json");

include '../config/db_connect.php';

$sql = "
SELECT
    attendance.attendance_id,
    attendance.attendance_date,
    attendance.period_no,
    attendance.status,
    attendance.remarks,

    students.student_id,
    students.roll_no,
    students.class,

    users.full_name AS student_name,

    subjects.subject_name,

    teacher_user.full_name AS teacher_name

FROM attendance

INNER JOIN students
ON attendance.student_id = students.student_id

INNER JOIN users
ON students.user_id = users.user_id

LEFT JOIN subjects
ON attendance.subject_id = subjects.subject_id

LEFT JOIN teachers
ON attendance.teacher_id = teachers.teacher_id

LEFT JOIN users AS teacher_user
ON teachers.user_id = teacher_user.user_id

ORDER BY attendance.attendance_date DESC
";

$result = mysqli_query($conn, $sql);

$attendance = [];

while ($row = mysqli_fetch_assoc($result)) {
    $attendance[] = $row;
}

echo json_encode([
    "status" => "success",
    "attendance" => $attendance
]);

?>