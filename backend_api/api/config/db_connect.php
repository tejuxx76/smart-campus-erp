<?php

$host = "127.0.0.1";
$user = "root";
$password = "";
$database = "school_management_system";
$port = 3306;

$conn = mysqli_connect($host, $user, $password, $database, $port);

if (!$conn) {
    die(json_encode([
        "status" => "error",
        "message" => "Database connection failed: " . mysqli_connect_error()
    ]));
}

?>