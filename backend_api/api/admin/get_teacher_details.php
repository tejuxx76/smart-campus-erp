<?php

header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json");

include '../config/db_connect.php';

$teacher_id = $_GET['teacher_id'] ?? '';

if ($teacher_id == '') {
    echo json_encode([
        "status" => "error",
        "message" => "Teacher ID required"
    ]);
    exit();
}

/* Teacher info */
$teacher_sql = "
SELECT
    teachers.*,
    users.full_name,
    users.email,
    users.phone,
    users.profile_image
FROM teachers
INNER JOIN users
ON teachers.user_id = users.user_id
WHERE teachers.teacher_id = '$teacher_id'
";

$teacher_result = mysqli_query($conn, $teacher_sql);
$teacher = mysqli_fetch_assoc($teacher_result);

if (!$teacher) {
    echo json_encode([
        "status" => "error",
        "message" => "Teacher not found"
    ]);
    exit();
}

$user_id = $teacher['user_id'];

/* Assigned subjects */
$subjects_sql = "
SELECT *
FROM subjects
WHERE teacher_id = '$teacher_id'
ORDER BY subject_name ASC
";

$subjects_query = mysqli_query($conn, $subjects_sql);
$subjects = [];

if ($subjects_query) {
    while ($row = mysqli_fetch_assoc($subjects_query)) {
        $subjects[] = $row;
    }
}

/* Timetable */
$timetable_sql = "
SELECT
    timetable.*,
    subjects.subject_name
FROM timetable
LEFT JOIN subjects
ON timetable.subject_id = subjects.subject_id
WHERE timetable.teacher_id = '$teacher_id'
ORDER BY
FIELD(timetable.day, 'Monday','Tuesday','Wednesday','Thursday','Friday','Saturday','Sunday'),
timetable.start_time ASC
";

$timetable_query = mysqli_query($conn, $timetable_sql);
$timetable = [];

if ($timetable_query) {
    while ($row = mysqli_fetch_assoc($timetable_query)) {
        $timetable[] = $row;
    }
}

/* Attendance classes taken */
$attendance_sql = "
SELECT
    attendance.attendance_id,
    attendance.attendance_date,
    attendance.period_no,
    attendance.status,
    attendance.remarks,
    students.class,
    students.roll_no,
    users.full_name AS student_name,
    subjects.subject_name
FROM attendance
LEFT JOIN students
ON attendance.student_id = students.student_id
LEFT JOIN users
ON students.user_id = users.user_id
LEFT JOIN subjects
ON attendance.subject_id = subjects.subject_id
WHERE attendance.teacher_id = '$teacher_id'
ORDER BY attendance.attendance_date DESC
LIMIT 20
";

$attendance_query = mysqli_query($conn, $attendance_sql);
$attendance_records = [];

if ($attendance_query) {
    while ($row = mysqli_fetch_assoc($attendance_query)) {
        $attendance_records[] = $row;
    }
}

$total_attendance_marked = 0;
$attendance_count_query = mysqli_query(
    $conn,
    "SELECT COUNT(*) AS total FROM attendance WHERE teacher_id='$teacher_id'"
);

if ($attendance_count_query) {
    $total_attendance_marked = mysqli_fetch_assoc($attendance_count_query)['total'] ?? 0;
}

/* Leave history */
$leave_sql = "
SELECT *
FROM leave_requests
WHERE user_id = '$user_id'
ORDER BY leave_id DESC
";

$leave_query = mysqli_query($conn, $leave_sql);
$leaves = [];

if ($leave_query) {
    while ($row = mysqli_fetch_assoc($leave_query)) {
        $leaves[] = $row;
    }
}

/* Summary */
$total_subjects = count($subjects);
$total_timetable = count($timetable);
$total_leaves = count($leaves);

echo json_encode([
    "status" => "success",
    "teacher" => $teacher,
    "summary" => [
        "total_subjects" => $total_subjects,
        "total_timetable" => $total_timetable,
        "attendance_marked" => $total_attendance_marked,
        "total_leaves" => $total_leaves
    ],
    "subjects" => $subjects,
    "timetable" => $timetable,
    "attendance_records" => $attendance_records,
    "leaves" => $leaves
]);

?>