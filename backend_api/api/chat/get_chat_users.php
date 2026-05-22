<?php

header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json");

include '../config/db_connect.php';

$current_role = $_GET['role'] ?? '';

if ($current_role == '') {
    echo json_encode([
        "status" => "error",
        "message" => "Role required"
    ]);
    exit();
}

if ($current_role == 'student') {
    $sql = "SELECT user_id, full_name, role FROM users WHERE role='teacher'";
} else if ($current_role == 'teacher') {
    $sql = "SELECT user_id, full_name, role FROM users WHERE role IN ('student','parent')";
} else if ($current_role == 'parent') {
    $sql = "SELECT user_id, full_name, role FROM users WHERE role='teacher'";
} else {
    $sql = "SELECT user_id, full_name, role FROM users WHERE role!='admin'";
}

$result = mysqli_query($conn, $sql);

$users = [];

while ($row = mysqli_fetch_assoc($result)) {
    $users[] = $row;
}

echo json_encode([
    "status" => "success",
    "users" => $users
]);

?>