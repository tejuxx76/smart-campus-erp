<?php

header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json");

include '../config/db_connect.php';

$subject_id = $_POST['subject_id'] ?? '';

$subject_name = $_POST['subject_name'] ?? '';
$subject_code = $_POST['subject_code'] ?? '';
$class = $_POST['class'] ?? '';
$semester = $_POST['semester'] ?? '';
$credits = $_POST['credits'] ?? '';
$teacher_id = $_POST['teacher_id'] ?? '';

$sql = "
UPDATE subjects SET

subject_name = '$subject_name',
subject_code = '$subject_code',
class = '$class',
semester = '$semester',
credits = '$credits',
teacher_id = '$teacher_id'

WHERE subject_id = '$subject_id'
";

if (mysqli_query($conn, $sql)) {

    echo json_encode([
        "status" => "success",
        "message" => "Subject updated successfully"
    ]);

} else {

    echo json_encode([
        "status" => "error",
        "message" => mysqli_error($conn)
    ]);
}
?>