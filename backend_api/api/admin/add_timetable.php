<?php
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: POST, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type");
header("Content-Type: application/json");

if ($_SERVER['REQUEST_METHOD'] == 'OPTIONS') exit();

include '../config/db_connect.php';

$class = $_POST['class'] ?? '';
$semester = $_POST['semester'] ?? '';
$day = $_POST['day'] ?? '';
$subject_id = $_POST['subject_id'] ?? '';
$teacher_id = $_POST['teacher_id'] ?? '';
$start_time = $_POST['start_time'] ?? '';
$end_time = $_POST['end_time'] ?? '';
$room_no = $_POST['room_no'] ?? '';

if ($class == '' || $day == '' || $subject_id == '' || $teacher_id == '' || $start_time == '' || $end_time == '') {
    echo json_encode(["status" => "error", "message" => "Required fields missing"]);
    exit();
}

$sql = "INSERT INTO timetable(class, semester, day, subject_id, teacher_id, start_time, end_time, room_no)
VALUES('$class', '$semester', '$day', '$subject_id', '$teacher_id', '$start_time', '$end_time', '$room_no')";

if (mysqli_query($conn, $sql)) {
    echo json_encode(["status" => "success", "message" => "Timetable added successfully"]);
} else {
    echo json_encode(["status" => "error", "message" => "Add failed"]);
}
?>