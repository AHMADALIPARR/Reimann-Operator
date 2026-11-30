<?php
declare(strict_types=1);

const MAGIC = "SLENC001";
const VERSION = 1;
const HEADER_SIZE = 32;
const DOMAIN = "SOVEREIGN-LEVIATHAN/CANARY/V1\x00";

function canary(
    string $key,
    string $namespace,
    string $fixture,
    string $payload
): string {
    $message =
        DOMAIN .
        pack("N", strlen($namespace)) . $namespace .
        pack("N", strlen($fixture)) . $fixture .
        hash("sha256", $payload, true);

    return substr(
        hash_hmac("sha256", $message, $key, true),
        0,
        16
    );
}

function encode(
    string $key,
    string $namespace,
    string $fixture,
    string $payload
): string {
    if (strlen($payload) > 0xFFFFFFFF) {
        throw new LengthException("Payload exceeds ABI limit");
    }

    return pack(
        "a8Na16N",
        MAGIC,
        VERSION,
        canary($key, $namespace, $fixture, $payload),
        strlen($payload)
    ) . $payload;
}

function verify(
    string $key,
    string $namespace,
    string $fixture,
    string $blob
): bool {
    if (strlen($blob) < HEADER_SIZE) {
        return false;
    }

    $header = unpack(
        "a8magic/Nversion/a16marker/Nlength",
        substr($blob, 0, HEADER_SIZE)
    );

    $payload = substr($blob, HEADER_SIZE);

    if (
        $header === false ||
        $header["magic"] !== MAGIC ||
        $header["version"] !== VERSION ||
        $header["length"] !== strlen($payload)
    ) {
        return false;
    }

    return hash_equals(
        canary($key, $namespace, $fixture, $payload),
        $header["marker"]
    );
}

try {
    if ($argc !== 5) {
        throw new RuntimeException(
            "Usage: canary.php encode|verify namespace fixture file"
        );
    }

    [, $operation, $namespace, $fixture, $file] = $argv;

    $hex = getenv("SL_CANARY_KEY");

    if ($hex === false || !preg_match('/\A[0-9a-fA-F]{64}\z/', $hex)) {
        throw new RuntimeException("Invalid or missing key");
    }

    $key = hex2bin($hex);
    $data = file_get_contents($file);

    if ($data === false) {
        throw new RuntimeException("Input read failure");
    }

    switch ($operation) {
        case "encode":
            $blob = encode($key, $namespace, $fixture, $data);
            if (fwrite(STDOUT, $blob) !== strlen($blob)) {
                throw new RuntimeException("Output write failure");
            }
            exit(0);

        case "verify":
            $valid = verify($key, $namespace, $fixture, $data);
            fwrite(STDOUT, $valid ? "ADMIT\n" : "REJECT\n");
            exit($valid ? 0 : 1);

        default:
            throw new RuntimeException("Unknown operation");
    }
} catch (Throwable $error) {
    fwrite(STDERR, $error->getMessage() . PHP_EOL);
    exit(2);
}
