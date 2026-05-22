<?php

header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json");

include '../config/db_connect.php';

$student_id = $_GET['student_id'] ?? '';

if ($student_id == '') {
    echo json_encode([
        "status" => "error",
        "message" => "Student ID required"
    ]);
    exit();
}

/* Student info */
$student_sql = "
SELECT
    students.*,
    users.full_name,
    users.email,
    users.phone,
    users.profile_image
FROM students
INNER JOIN users
ON students.user_id = users.user_id
WHERE students.student_id = '$student_id'
";

$student_result = mysqli_query($conn, $student_sql);
$student = mysqli_fetch_assoc($student_result);

if (!$student) {
    echo json_encode([
        "status" => "error",
        "message" => "Student not found"
    ]);
    exit();
}

$user_id = $student['user_id'];

/* Attendance summary */
$present = mysqli_fetch_assoc(mysqli_query(
    $conn,
    "SELECT COUNT(*) AS total FROM attendance WHERE student_id='$student_id' AND status='Present'"
))['total'] ?? 0;

$absent = mysqli_fetch_assoc(mysqli_query(
    $conn,
    "SELECT COUNT(*) AS total FROM attendance WHERE student_id='$student_id' AND status='Absent'"
))['total'] ?? 0;

$late = mysqli_fetch_assoc(mysqli_query(
    $conn,
    "SELECT COUNT(*) AS total FROM attendance WHERE student_id='$student_id' AND status='Late'"
))['total'] ?? 0;

$total_attendance = $present + $absent + $late;

$attendance_percentage = 0;

if ($total_attendance > 0) {
    $attendance_percentage = round(($present / $total_attendance) * 100, 2);
}

/* Results */
$results_sql = "
SELECT
    results.*,
    subjects.subject_name
FROM results
LEFT JOIN subjects
ON results.subject_id = subjects.subject_id
WHERE results.student_id = '$student_id'
ORDER BY results.result_date DESC
";

$results_query = mysqli_query($conn, $results_sql);
$results = [];

while ($row = mysqli_fetch_assoc($results_query)) {
    $results[] = $row;
}

/* Fees */
$fees_sql = "
SELECT *
FROM fees
WHERE student_id = '$student_id'
ORDER BY fee_id DESC
";

$fees_query = mysqli_query($conn, $fees_sql);
$fees = [];

$total_fee = 0;
$total_paid = 0;
$total_due = 0;

while ($row = mysqli_fetch_assoc($fees_query)) {
    $fees[] = $row;

    $total_fee += floatval($row['total_amount']);
    $total_paid += floatval($row['paid_amount']);
    $total_due += floatval($row['due_amount']);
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

/* Subjects for student's class */
$subject_sql = "
SELECT *
FROM subjects
WHERE class = '{$student['class']}'
ORDER BY subject_name ASC
";

$subject_query = mysqli_query($conn, $subject_sql);
$subjects = [];

if ($subject_query) {
    while ($row = mysqli_fetch_assoc($subject_query)) {
        $subjects[] = $row;
    }
}

echo json_encode([
    "status" => "success",
    "student" => $student,
    "attendance" => [
        "present" => $present,
        "absent" => $absent,
        "late" => $late,
        "total" => $total_attendance,
        "percentage" => $attendance_percentage
    ],
    "fees_summary" => [
        "total_fee" => $total_fee,
        "total_paid" => $total_paid,
        "total_due" => $total_due
    ],
    "results" => $results,
    "fees" => $fees,
    "leaves" => $leaves,
    "subjects" => $subjects
]);

?>