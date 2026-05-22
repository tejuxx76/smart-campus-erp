<?php
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: POST, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type");
header("Content-Type: application/json");

if ($_SERVER['REQUEST_METHOD'] == 'OPTIONS') exit();

include '../config/db_connect.php';

$student_id = $_POST['student_id'] ?? '';
$subject_id = $_POST['subject_id'] ?? '';
$exam_name = $_POST['exam_name'] ?? '';
$marks_obtained = $_POST['marks_obtained'] ?? '';
$total_marks = $_POST['total_marks'] ?? '';
$remarks = $_POST['remarks'] ?? '';
$result_date = $_POST['result_date'] ?? '';

if ($student_id == '' || $subject_id == '' || $exam_name == '' || $marks_obtained == '' || $total_marks == '' || $result_date == '') {
    echo json_encode(["status" => "error", "message" => "All required fields missing"]);
    exit();
}

$percentage = ($marks_obtained / $total_marks) * 100;

if ($percentage >= 90) $grade = "A+";
else if ($percentage >= 75) $grade = "A";
else if ($percentage >= 60) $grade = "B";
else if ($percentage >= 45) $grade = "C";
else $grade = "F";

$sql = "INSERT INTO results(student_id, subject_id, exam_name, marks_obtained, total_marks, grade, remarks, result_date)
VALUES('$student_id', '$subject_id', '$exam_name', '$marks_obtained', '$total_marks', '$grade', '$remarks', '$result_date')";

if (mysqli_query($conn, $sql)) {
    echo json_encode(["status" => "success", "message" => "Result added successfully"]);
} else {
    echo json_encode(["status" => "error", "message" => "Result add failed"]);
}
?>