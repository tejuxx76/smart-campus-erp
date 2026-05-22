<?php

header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: POST");
header("Content-Type: application/json");

include '../config/db_connect.php';

$user_id = $_POST['user_id'] ?? '';

if ($user_id == '') {

    echo json_encode([
        "status" => "error",
        "message" => "User ID required"
    ]);

    exit();
}

if (!isset($_FILES['image'])) {

    echo json_encode([
        "status" => "error",
        "message" => "Image required"
    ]);

    exit();
}

$image = $_FILES['image'];

$extension = pathinfo($image['name'], PATHINFO_EXTENSION);

$file_name =
    "profile_" .
    time() .
    "_" .
    rand(1000,9999) .
    "." .
    $extension;

$upload_path =
    "../../uploads/profiles/" .
    $file_name;

if (move_uploaded_file($image['tmp_name'], $upload_path)) {

    $image_path =
        "uploads/profiles/" .
        $file_name;

    $sql = "
    UPDATE users
    SET profile_image='$image_path'
    WHERE user_id='$user_id'
    ";

    if (mysqli_query($conn, $sql)) {

        echo json_encode([
            "status" => "success",
            "message" => "Profile image uploaded",
            "image" => $image_path
        ]);

    } else {

        echo json_encode([
            "status" => "error",
            "message" => "Database update failed"
        ]);
    }

} else {

    echo json_encode([
        "status" => "error",
        "message" => "Image upload failed"
    ]);
}

?>