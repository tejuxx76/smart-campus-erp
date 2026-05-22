<?php

header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json");

include '../config/db_connect.php';

$sql = "
SELECT
    timetable.timetable_id,
    timetable.class,
    timetable.semester,
    timetable.day,
    timetable.start_time,
    timetable.end_time,
    timetable.room_no,

    subjects.subject_name,
    subjects.subject_code,

    users.full_name AS teacher_name

FROM timetable

LEFT JOIN subjects
ON timetable.subject_id = subjects.subject_id

LEFT JOIN teachers
ON timetable.teacher_id = teachers.teacher_id

LEFT JOIN users
ON teachers.user_id = users.user_id

ORDER BY
    FIELD(timetable.day, 'Monday','Tuesday','Wednesday','Thursday','Friday','Saturday'),
    timetable.start_time ASC
";

$result = mysqli_query($conn, $sql);

$timetable = [];

while ($row = mysqli_fetch_assoc($result)) {
    $timetable[] = $row;
}

echo json_encode([
    "status" => "success",
    "timetable" => $timetable
]);

?>