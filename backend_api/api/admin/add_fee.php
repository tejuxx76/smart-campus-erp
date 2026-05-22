<?php
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: POST, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type");
header("Content-Type: application/json");

if ($_SERVER['REQUEST_METHOD'] == 'OPTIONS') exit();

include '../config/db_connect.php';

$student_id = $_POST['student_id'] ?? '';
$total_amount = $_POST['total_amount'] ?? '';
$paid_amount = $_POST['paid_amount'] ?? '';
$payment_method = $_POST['payment_method'] ?? '';
$transaction_id = $_POST['transaction_id'] ?? '';
$payment_date = $_POST['payment_date'] ?? '';
$due_date = $_POST['due_date'] ?? '';

if ($student_id == '' || $total_amount == '' || $paid_amount == '' || $due_date == '') {
    echo json_encode(["status" => "error", "message" => "Required fields missing"]);
    exit();
}

$due_amount = $total_amount - $paid_amount;

if ($paid_amount <= 0) {
    $payment_status = "Pending";
} else if ($due_amount <= 0) {
    $payment_status = "Paid";
    $due_amount = 0;
} else {
    $payment_status = "Partial";
}

$sql = "INSERT INTO fees
(student_id, total_amount, paid_amount, due_amount, payment_method, transaction_id, payment_status, payment_date, due_date)
VALUES
('$student_id', '$total_amount', '$paid_amount', '$due_amount', '$payment_method', '$transaction_id', '$payment_status', '$payment_date', '$due_date')";

if (mysqli_query($conn, $sql)) {
    echo json_encode(["status" => "success", "message" => "Fee added successfully"]);
} else {
    echo json_encode(["status" => "error", "message" => "Fee add failed"]);
}
?>