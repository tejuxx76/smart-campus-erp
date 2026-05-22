<?php

header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json");

include '../config/db_connect.php';

function safeCount($conn, $sql) {

    $result = mysqli_query($conn, $sql);

    if (!$result) {
        return 0;
    }

    $row = mysqli_fetch_assoc($result);

    return $row['total'] ?? 0;
}

$total_students =
safeCount($conn,
"SELECT COUNT(*) AS total FROM students");

$total_teachers =
safeCount($conn,
"SELECT COUNT(*) AS total FROM teachers");

$total_staff =
safeCount($conn,
"SELECT COUNT(*) AS total FROM staff");

$total_parents =
safeCount($conn,
"SELECT COUNT(*) AS total FROM parents");

$present =
safeCount($conn,
"SELECT COUNT(*) AS total
FROM attendance
WHERE status='Present'");

$absent =
safeCount($conn,
"SELECT COUNT(*) AS total
FROM attendance
WHERE status='Absent'");

$late =
safeCount($conn,
"SELECT COUNT(*) AS total
FROM attendance
WHERE status='Late'");

$fees_total =
safeCount($conn,
"SELECT IFNULL(SUM(total_amount),0) AS total
FROM fees");

$fees_paid =
safeCount($conn,
"SELECT IFNULL(SUM(paid_amount),0) AS total
FROM fees");

$fees_due =
safeCount($conn,
"SELECT IFNULL(SUM(due_amount),0) AS total
FROM fees");

echo json_encode([

    "status" => "success",

    "data" => [

        "users" => [

            "students" => $total_students,
            "teachers" => $total_teachers,
            "staff" => $total_staff,
            "parents" => $total_parents,
        ],

        "attendance" => [

            "present" => $present,
            "absent" => $absent,
            "late" => $late,
        ],

        "fees" => [

            "total" => $fees_total,
            "paid" => $fees_paid,
            "due" => $fees_due,
        ],
    ]
]);

?>