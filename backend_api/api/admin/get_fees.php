<?php

header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json");

include '../config/db_connect.php';

$sql = "
SELECT
    fees.fee_id,
    fees.total_amount,
    fees.paid_amount,
    fees.due_amount,
    fees.payment_method,
    fees.transaction_id,
    fees.payment_status,
    fees.payment_date,
    fees.due_date,

    students.roll_no,
    students.class,

    users.full_name AS student_name

FROM fees

INNER JOIN students
ON fees.student_id = students.student_id

INNER JOIN users
ON students.user_id = users.user_id

ORDER BY fees.fee_id DESC
";

$result = mysqli_query($conn, $sql);

$fees = [];

while ($row = mysqli_fetch_assoc($result)) {
    $fees[] = $row;
}

echo json_encode([
    "status" => "success",
    "fees" => $fees
]);

?>