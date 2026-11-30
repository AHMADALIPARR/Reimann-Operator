<?php
// evidence_ledger.php — append-only SHA-256 hash chain
// Exclusive lock; full chain validation before append.

function hash_file_sha256(string $path): string {
    return hash_file('sha256', $path);
}

function verify_chain_unlocked($fp): bool {
    rewind($fp);
    $prev = '';
    while (($line = fgets($fp)) !== false) {
        $line = rtrim($line);
        if ($line === '') continue;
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

function append_entry(string $ledger, array $entry): void {
    $fp = fopen($ledger, 'c+');
    if (!$fp) { throw new RuntimeException('cannot open ledger'); }
    if (!flock($fp, LOCK_EX)) { fclose($fp); throw new RuntimeException('lock failed'); }
    if (!verify_chain_unlocked($fp)) {
        flock($fp, LOCK_UN);
        fclose($fp);
        throw new RuntimeException('existing chain invalid; refusing append');
    }
    rewind($fp);
    $prev = '';
    while (($line = fgets($fp)) !== false) {
        $line = rtrim($line);
        if ($line === '') continue;
        $last = json_decode($line, true);
        $prev = $last['current_hash'] ?? '';
    }
    $entry['previous_hash'] = $prev;
    $canonical = json_encode($entry, JSON_UNESCAPED_SLASHES | JSON_UNESCAPED_UNICODE);
    $entry['current_hash'] = hash('sha256', $canonical);
    fseek($fp, 0, SEEK_END);
    fwrite($fp, json_encode($entry) . "\n");
    fflush($fp);
    flock($fp, LOCK_UN);
    fclose($fp);
}

function verify_chain(string $ledger): bool {
    $fp = fopen($ledger, 'r');
    if (!$fp) return false;
    if (!flock($fp, LOCK_SH)) { fclose($fp); return false; }
    $ok = verify_chain_unlocked($fp);
    flock($fp, LOCK_UN);
    fclose($fp);
    return $ok;
}
