<?php

header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: POST, GET, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type");
header("Content-Type: application/json");

if ($_SERVER['REQUEST_METHOD'] == 'OPTIONS') {
    exit();
}

include '../config/db_connect.php';

if ($_SERVER['REQUEST_METHOD'] == 'POST') {

    if (isset($_POST['email']) && isset($_POST['password'])) {

        $email = $_POST['email'];
        $password = $_POST['password'];

        $sql = "SELECT * FROM users WHERE email='$email'";
        $result = mysqli_query($conn, $sql);

        if (mysqli_num_rows($result) > 0) {

            $user = mysqli_fetch_assoc($result);

            if ($password == $user['password']) {

                echo json_encode([
                    "status" => "success",
                    "message" => "Login Successful",
                    "user" => [
                        "user_id" => $user['user_id'],
                        "full_name" => $user['full_name'],
                        "email" => $user['email'],
                        "role" => $user['role'],
                        "profile_image" => $user['profile_image']
                    ]
                ]);

            } else {
                echo json_encode([
                    "status" => "error",
                    "message" => "Wrong Password"
                ]);
            }

        } else {
            echo json_encode([
                "status" => "error",
                "message" => "User Not Found"
            ]);
        }

    } else {
        echo json_encode([
            "status" => "error",
            "message" => "Email and Password Required"
        ]);
    }

} else {
    echo json_encode([
        "status" => "error",
        "message" => "Invalid Request Method"
    ]);
}

?>