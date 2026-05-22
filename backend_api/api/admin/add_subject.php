<?php

header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json");

include '../config/db_connect.php';

$subject_name = $_POST['subject_name'] ?? '';
$subject_code = $_POST['subject_code'] ?? '';
$class = $_POST['class'] ?? '';
$semester = $_POST['semester'] ?? '';
$credits = $_POST['credits'] ?? '';
$teacher_id = $_POST['teacher_id'] ?? '';

if (
    empty($subject_name) ||
    empty($subject_code) ||
    empty($class)
) {
    echo json_encode([
        "status" => "error",
        "message" => "Required fields missing"
    ]);
    exit;
}

$sql = "
INSERT INTO subjects
(subject_name, subject_code, class, semester, credits, teacher_id)

VALUES
('$subject_name', '$subject_code', '$class', '$semester', '$credits', '$teacher_id')
";

if (mysqli_query($conn, $sql)) {

    echo json_encode([
        "status" => "success",
        "message" => "Subject added successfully"
    ]);

} else {

    echo json_encode([
        "status" => "error",
        "message" => mysqli_error($conn)
    ]);
}
?>