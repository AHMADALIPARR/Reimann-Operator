<?php
// evidence_ledger.php — append-only SHA-256 hash chain for RED-Mathieu research
// Uses only native PHP hash functions. No external dependencies.

function hash_file_sha256(string $path): string {
    return hash_file('sha256', $path);
}

function append_entry(string $ledger, array $entry): void {
    $prev = '';
    if (file_exists($ledger)) {
        $lines = file($ledger, FILE_IGNORE_NEW_LINES | FILE_SKIP_EMPTY_LINES);
        if ($lines) {
            $last = json_decode(end($lines), true);
            $prev = $last['current_hash'] ?? '';
        }
    }
    $entry['previous_hash'] = $prev;
    $canonical = json_encode($entry, JSON_UNESCAPED_SLASHES | JSON_UNESCAPED_UNICODE);
    $entry['current_hash'] = hash('sha256', $canonical);
    file_put_contents($ledger, json_encode($entry) . "\n", FILE_APPEND | LOCK_EX);
}

function verify_chain(string $ledger): bool {
    $lines = file($ledger, FILE_IGNORE_NEW_LINES | FILE_SKIP_EMPTY_LINES);
    $prev = '';
    foreach ($lines as $line) {
        $e = json_decode($line, true);
        if (($e['previous_hash'] ?? '') !== $prev) return false;
        $check = $e;
        unset($check['current_hash']);
        $canonical = json_encode($check, JSON_UNESCAPED_SLASHES | JSON_UNESCAPED_UNICODE);
        if (hash('sha256', $canonical) !== ($e['current_hash'] ?? '')) return false;
        $prev = $e['current_hash'];
    }
    return true;
}
