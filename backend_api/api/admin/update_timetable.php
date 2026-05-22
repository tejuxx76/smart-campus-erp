<?php
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: POST, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type");
header("Content-Type: application/json");

if ($_SERVER['REQUEST_METHOD'] == 'OPTIONS') exit();

include '../config/db_connect.php';

$timetable_id = $_POST['timetable_id'] ?? '';
$class = $_POST['class'] ?? '';
$semester = $_POST['semester'] ?? '';
$day = $_POST['day'] ?? '';
$start_time = $_POST['start_time'] ?? '';
$end_time = $_POST['end_time'] ?? '';
$room_no = $_POST['room_no'] ?? '';

if ($timetable_id == '' || $class == '' || $day == '' || $start_time == '' || $end_time == '') {
    echo json_encode(["status" => "error", "message" => "Required fields missing"]);
    exit();
}

$sql = "UPDATE timetable SET
class='$class',
semester='$semester',
day='$day',
start_time='$start_time',
end_time='$end_time',
room_no='$room_no'
WHERE timetable_id='$timetable_id'";

if (mysqli_query($conn, $sql)) {
    echo json_encode(["status" => "success", "message" => "Timetable updated successfully"]);
} else {
    echo json_encode(["status" => "error", "message" => "Update failed"]);
}
?>