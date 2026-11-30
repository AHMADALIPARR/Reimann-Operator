#!/bin/sh
# micro_soc.sh — Micro Security Operations Center for the SLENC001
# signed-blob format. POSIX shell dispatcher; PHP CLI (canary.php) is
# the binary encoding engine. No Python, no Composer, no external
# packages, no database. State lives in plain files under $SOC_STATE.
#
# The codec (canary/encode/verify) lives in canary.php and remains the
# source of truth. This layer adds: ingest, reason codes, correlation
# rules, dedup, alerting, triage.
#
# Usage:
#   micro_soc.sh submit <namespace> <fixture> <blobfile> [source]
#   micro_soc.sh report
#   micro_soc.sh snapshot
#   micro_soc.sh export <path>
#   micro_soc.sh encode <namespace> <fixture> <file>
#   micro_soc.sh verify <namespace> <fixture> <file>
#   micro_soc.sh demo
#
# Env:
#   SL_CANARY_KEY   64 hex chars (32-byte key), required for submit/encode/verify
#   SOC_STATE       state directory (default ${TMPDIR:-/tmp}/micro-soc)
#   CANARY_PHP      path to canary.php (default: same dir as this script)
#   SOC_REPLAY_WINDOW   seconds (default 300)
#   SOC_BRUTE_WINDOW    seconds (default 60)
#   SOC_BRUTE_THRESHOLD count (default 5)
#   SOC_DEDUP_WINDOW    seconds (default 60)

# ---------------------------------------------------------------------
# config
# ---------------------------------------------------------------------
SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
CANARY_PHP=${CANARY_PHP:-"$SCRIPT_DIR/canary.php"}
SOC_STATE=${SOC_STATE:-${TMPDIR:-/tmp}/micro-soc}
REPLAY_WINDOW=${SOC_REPLAY_WINDOW:-300}
BRUTE_WINDOW=${SOC_BRUTE_WINDOW:-60}
BRUTE_THRESHOLD=${SOC_BRUTE_THRESHOLD:-5}
DEDUP_WINDOW=${SOC_DEDUP_WINDOW:-60}
HEADER_SIZE=32

# ---------------------------------------------------------------------
# helpers
# ---------------------------------------------------------------------
die() { printf '%s\n' "$1" >&2; exit 1; }

need_cmd() {
    command -v "$1" >/dev/null 2>&1 || die "missing required command: $1"
}

# filename-safe: keep alphanumerics, dot, dash, underscore; rest -> _
sanitize() {
    printf '%s' "$1" | tr -c 'A-Za-z0-9._-' '_'
}

# JSON string escape: backslash, double-quote; strip control chars.
json_escape() {
    printf '%s' "$1" | sed -e 's/\\/\\\\/g' -e 's/"/\\"/g' | tr -d '\000-\037'
}

state_init() {
    mkdir -p "$SOC_STATE/seen" "$SOC_STATE/markers" \
             "$SOC_STATE/rejects" "$SOC_STATE/dedup" || die "cannot create state dir"
    [ -f "$SOC_STATE/counters" ] || : > "$SOC_STATE/counters"
    [ -f "$SOC_STATE/alerts.jsonl" ] || : > "$SOC_STATE/alerts.jsonl"
}

# counters file: lines "key value"
counter_inc() {
    # $1 = key
    key=$1
    if grep -q "^$key " "$SOC_STATE/counters" 2>/dev/null; then
        awk -v k="$key" '$1==k{$2=$2+1} {print}' "$SOC_STATE/counters" \
            > "$SOC_STATE/counters.tmp" && mv "$SOC_STATE/counters.tmp" "$SOC_STATE/counters"
    else
        printf '%s 1\n' "$key" >> "$SOC_STATE/counters"
    fi
}

counter_get() {
    # $1 = key ; prints value or 0
    awk -v k="$1" '$1==k{print $2; found=1} END{if(!found) print 0}' "$SOC_STATE/counters"
}

sha256_file() {
    # $1 = file ; prints hex digest
    sha256sum "$1" | cut -d' ' -f1
}

# hex of a byte range in a file (lowercase, no spaces)
blob_hex() {
    # $1=file $2=skip $3=count
    dd if="$1" bs=1 skip="$2" count="$3" 2>/dev/null | od -An -tx1 | tr -d ' \n'
}

# big-endian unsigned 32-bit at a byte offset, as decimal
blob_u32be() {
    # $1=file $2=skip
    hex=$(blob_hex "$1" "$2" 4)
    printf '%d' "$((0x$hex))"
}

# ---------------------------------------------------------------------
# codec inspection (mirror of canary.php verify, with a reason code)
# prints: "<reason> <markerhex>"  (markerhex empty when truncated)
# ---------------------------------------------------------------------
inspect_blob() {
    # $1=namespace $2=fixture $3=blobfile
    ns=$1; fixture=$2; blob=$3
    size=$(wc -c < "$blob" | tr -d ' ')
    if [ "$size" -lt "$HEADER_SIZE" ]; then
        printf 'TRUNCATED\n'
        return
    fi
    magic=$(head -c 8 "$blob")
    markerhex=$(blob_hex "$blob" 12 16)
    if [ "$magic" != "SLENC001" ]; then
        printf 'BAD_MAGIC %s\n' "$markerhex"
        return
    fi
    version=$(blob_u32be "$blob" 8)
    if [ "$version" -ne 1 ]; then
        printf 'BAD_VERSION %s\n' "$markerhex"
        return
    fi
    length=$(blob_u32be "$blob" 28)
    if [ "$length" -ne $((size - HEADER_SIZE)) ]; then
        printf 'LENGTH_MISMATCH %s\n' "$markerhex"
        return
    fi
    if php "$CANARY_PHP" verify "$ns" "$fixture" "$blob" >/dev/null 2>&1; then
        printf 'OK %s\n' "$markerhex"
    else
        printf 'MARKER_MISMATCH %s\n' "$markerhex"
    fi
}

# ---------------------------------------------------------------------
# rules: rule -> name, severity label, severity rank, triage action
# ---------------------------------------------------------------------
rule_info() {
    # $1=rule ; prints "name|severity|rank|action"
    case $1 in
        SOC-001) printf 'TAMPER|HIGH|3|Re-encode from a trusted producer; never repair in place.' ;;
        SOC-002) printf 'REPLAY|MEDIUM|2|Enforce nonce/clock discipline; reject duplicates at the edge.' ;;
        SOC-003) printf 'SUBSTITUTION|CRITICAL|4|Isolate the sending node - marker belongs to another identity.' ;;
        SOC-004) printf 'BRUTE_FORCE|HIGH|3|Rate-limit / block source; audit key handling on that node.' ;;
        SOC-005) printf 'VERSION_DRIFT|MEDIUM|2|Check for a stale or downgraded producer binary.' ;;
        SOC-006) printf 'TRUNCATION_PROBE|LOW|1|Confirm framing/transport; usually a bug or a scanner.' ;;
    esac
}

# emit an alert, with dedup. Prints the alert JSON line when emitted,
# prints nothing (exit 1) when suppressed by dedup.
# $1=rule $2=source $3=namespace $4=fixture $5=reason $6=detail $7=digest $8=now
emit_alert() {
    rule=$1; source=$2; namespace=$3; fixture=$4
    reason=$5; detail=$6; digest=$7; now=$8
    info=$(rule_info "$rule")
    name=${info%%|*}; rest=${info#*|}
    sev=${rest%%|*}; rest=${rest#*|}
    rank=${rest%%|*}; action=${rest#*|}

    dkey=$(sanitize "$rule")_$(sanitize "$source")_$(sanitize "$namespace")
    dfile="$SOC_STATE/dedup/$dkey"
    if [ -f "$dfile" ]; then
        oldts=$(cut -d'|' -f1 "$dfile")
        oldcount=$(cut -d'|' -f2 "$dfile")
        if [ $((now - oldts)) -lt "$DEDUP_WINDOW" ]; then
            newcount=$((oldcount + 1))
            printf '%s|%s\n' "$oldts" "$newcount" > "$dfile"
            bump_alert_count "$rule" "$source" "$namespace" "$newcount"
            return 1
        fi
    fi
    printf '%s|1\n' "$now" > "$dfile"

    dig16=$(printf '%s' "$digest" | cut -c1-16)
    line=$(printf '{"action":"%s","count":1,"detail":"%s","digest":"%s","fixture_id":"%s","name":"%s","namespace":"%s","reason":"%s","rule":"%s","severity":"%s","source":"%s","ts":%s}' \
        "$(json_escape "$action")" "$(json_escape "$detail")" "$dig16" \
        "$(json_escape "$fixture")" "$name" "$(json_escape "$namespace")" \
        "$reason" "$rule" "$sev" "$(json_escape "$source")" "$now")
    printf '%s\n' "$line" >> "$SOC_STATE/alerts.jsonl"
    printf '%s\n' "$line"
    return 0
}

# update the count field of the most recent matching alert line
bump_alert_count() {
    # $1=rule $2=source $3=namespace $4=newcount
    rule=$1; source=$2; namespace=$3; newcount=$4
    f="$SOC_STATE/alerts.jsonl"
    [ -s "$f" ] || return 0
    esc_src=$(json_escape "$source"); esc_ns=$(json_escape "$namespace")
    line=$(grep -n "\"rule\":\"$rule\"" "$f" | grep "\"source\":\"$esc_src\"" | grep "\"namespace\":\"$esc_ns\"" | tail -1 | cut -d: -f1)
    [ -n "$line" ] || return 0
    awk -v n="$line" -v c="$newcount" 'NR==n{sub(/"count":[0-9]+/, "\"count\":" c)} {print}' "$f" > "$f.tmp" && mv "$f.tmp" "$f"
}

# ---------------------------------------------------------------------
# ingest
# ---------------------------------------------------------------------
# submit <namespace> <fixture> <blobfile> [source]
# prints verdict line, then any newly emitted alert lines
submit() {
    namespace=$1; fixture=$2; blob=$3; source=${4:-unknown}
    [ -f "$blob" ] || die "blob file not found: $blob"
    [ -n "$SL_CANARY_KEY" ] || die "SL_CANARY_KEY not set"
    state_init
    now=$(date +%s)
    digest=$(sha256_file "$blob")

    set -- $(inspect_blob "$namespace" "$fixture" "$blob")
    reason=$1; markerhex=${2:-}

    counter_inc events
    counter_inc "reason:$reason"

    if [ "$reason" = "OK" ]; then
        counter_inc accepted
        # record marker ownership
        if [ -n "$markerhex" ]; then
            mfile="$SOC_STATE/markers/$markerhex"
            grep -qxF "$namespace|$fixture" "$mfile" 2>/dev/null || printf '%s|%s\n' "$namespace" "$fixture" >> "$mfile"
        fi
        # replay check
        sfile="$SOC_STATE/seen/$digest"
        if [ -f "$sfile" ]; then
            prev=$(cat "$sfile")
            prevts=${prev%%|*}; prevrest=${prev#*|}; prevns=${prevrest%%|*}
            if [ $((now - prevts)) -le "$REPLAY_WINDOW" ]; then
                emit_alert SOC-002 "$source" "$namespace" "$fixture" "$reason" \
                    "re-accepted blob first seen $((now - prevts))s ago under ns='$prevns'" \
                    "$digest" "$now"
            fi
        fi
        printf '%s|%s|%s\n' "$now" "$namespace" "$fixture" > "$sfile"
        printf 'ACCEPT\n'
    else
        counter_inc rejected

        substituted=0
        # SOC-003 — marker is known-good under a different identity
        if [ -n "$markerhex" ]; then
            mfile="$SOC_STATE/markers/$markerhex"
            if [ -f "$mfile" ] && ! grep -qxF "$namespace|$fixture" "$mfile"; then
                owner=$(head -1 "$mfile")
                ons=${owner%%|*}; ofid=${owner#*|}
                emit_alert SOC-003 "$source" "$namespace" "$fixture" "$reason" \
                    "marker issued for ns='$ons' fid='$ofid', presented as ns='$namespace' fid='$fixture'" \
                    "$digest" "$now"
                substituted=1
            fi
        fi

        # SOC-002 — exact blob replayed (only when not already substitution)
        if [ "$substituted" -eq 0 ]; then
            sfile="$SOC_STATE/seen/$digest"
            if [ -f "$sfile" ]; then
                prev=$(cat "$sfile")
                prevts=${prev%%|*}; prevrest=${prev#*|}; prevns=${prevrest%%|*}
                if [ $((now - prevts)) -le "$REPLAY_WINDOW" ]; then
                    emit_alert SOC-002 "$source" "$namespace" "$fixture" "$reason" \
                        "blob previously accepted $((now - prevts))s ago by source ns='$prevns'" \
                        "$digest" "$now"
                fi
            fi
        fi

        # SOC-001 / 005 / 006 — reason-specific
        case $reason in
            BAD_MAGIC|LENGTH_MISMATCH|MARKER_MISMATCH)
                emit_alert SOC-001 "$source" "$namespace" "$fixture" "$reason" \
                    "integrity check failed: $reason" "$digest" "$now"
                ;;
            BAD_VERSION)
                version=$(blob_u32be "$blob" 8)
                emit_alert SOC-005 "$source" "$namespace" "$fixture" "$reason" \
                    "header version=$version expected=1" "$digest" "$now"
                ;;
            TRUNCATED)
                size=$(wc -c < "$blob" | tr -d ' ')
                emit_alert SOC-006 "$source" "$namespace" "$fixture" "$reason" \
                    "blob ${size}B < header ${HEADER_SIZE}B" "$digest" "$now"
                ;;
        esac

        # SOC-004 — burst from one source
        rfile="$SOC_STATE/rejects/$(sanitize "$source")"
        : >> "$rfile"
        printf '%s\n' "$now" >> "$rfile"
        # prune older than window, count the rest
        kept=$(awk -v now="$now" -v w="$BRUTE_WINDOW" '$1 > now - w' "$rfile")
        printf '%s\n' "$kept" > "$rfile"
        count=$(printf '%s\n' "$kept" | grep -c .)
        if [ "$count" -ge "$BRUTE_THRESHOLD" ]; then
            emit_alert SOC-004 "$source" "$namespace" "$fixture" "$reason" \
                "$count rejects from '$source' in ${BRUTE_WINDOW}s window" \
                "$digest" "$now"
        fi
        printf 'REJECT/%s\n' "$reason"
    fi
}

# ---------------------------------------------------------------------
# reporting
# ---------------------------------------------------------------------
snapshot() {
    state_init
    events=$(counter_get events); accepted=$(counter_get accepted)
    rejected=$(counter_get rejected)
    alerts=$(awk 'END{print NR}' "$SOC_STATE/alerts.jsonl")
    by_sev=$(awk -F'"severity":"' '{if(NF>1){split($2,a,"\""); c[a[1]]++}} END{for(k in c) printf "%s=%s ", k, c[k]}' "$SOC_STATE/alerts.jsonl" 2>/dev/null)
    by_rule=$(awk -F'"rule":"' '{if(NF>1){split($2,a,"\""); c[a[1]]++}} END{for(k in c) printf "%s=%s ", k, c[k]}' "$SOC_STATE/alerts.jsonl" 2>/dev/null)
    printf '{"accepted":%s,"alerts":%s,"by_rule":"%s","by_severity":"%s","events":%s,"rejected":%s}\n' \
        "$accepted" "$alerts" "$by_rule" "$by_sev" "$events" "$rejected"
}

report() {
    state_init
    events=$(counter_get events); accepted=$(counter_get accepted)
    rejected=$(counter_get rejected)
    alerts=$(awk 'END{print NR}' "$SOC_STATE/alerts.jsonl")
    bar='======================================================================'
    printf '%s\n' "$bar"
    printf ' MICRO-SOC REPORT\n'
    printf '%s\n' "$bar"
    printf ' events=%s  accepted=%s  rejected=%s  alerts=%s\n' "$events" "$accepted" "$rejected" "$alerts"
    reasons=$(awk '$1 ~ /^reason:/ {sub(/^reason:/,"",$1); printf "%s=%s  ", $1, $2}' "$SOC_STATE/counters")
    printf ' reasons  %s\n' "$reasons"
    printf '%s\n' '----------------------------------------------------------------------'
    # alerts sorted by severity rank desc, then ts
    if [ -s "$SOC_STATE/alerts.jsonl" ]; then
        awk -F'"' '
            /"severity":"CRITICAL"/ {r=4}
            /"severity":"HIGH"/     {r=3}
            /"severity":"MEDIUM"/   {r=2}
            /"severity":"LOW"/      {r=1}
            {print (4-r) "\t" $0}
        ' "$SOC_STATE/alerts.jsonl" | sort -t'	' -k1,1n | cut -f2- | while IFS= read -r line; do
            sev=$(printf '%s' "$line" | sed -n 's/.*"severity":"\([^"]*\)".*/\1/p')
            rule=$(printf '%s' "$line" | sed -n 's/.*"rule":"\([^"]*\)".*/\1/p')
            name=$(printf '%s' "$line" | sed -n 's/.*"name":"\([^"]*\)".*/\1/p')
            count=$(printf '%s' "$line" | sed -n 's/.*"count":\([0-9]*\).*/\1/p')
            src=$(printf '%s' "$line" | sed -n 's/.*"source":"\([^"]*\)".*/\1/p')
            ns=$(printf '%s' "$line" | sed -n 's/.*"namespace":"\([^"]*\)".*/\1/p')
            fid=$(printf '%s' "$line" | sed -n 's/.*"fixture_id":"\([^"]*\)".*/\1/p')
            reason=$(printf '%s' "$line" | sed -n 's/.*"reason":"\([^"]*\)".*/\1/p')
            detail=$(printf '%s' "$line" | sed -n 's/.*"detail":"\([^"]*\)".*/\1/p')
            action=$(printf '%s' "$line" | sed -n 's/.*"action":"\([^"]*\)".*/\1/p')
            printf ' [%s] %s %s  x%s  src=%s ns=%s fid=%s\n' "$sev" "$rule" "$name" "$count" "$src" "$ns" "$fid"
            printf '     reason : %s\n' "$reason"
            printf '     detail : %s\n' "$detail"
            printf '     action : %s\n' "$action"
        done
    fi
    printf '%s\n' "$bar"
}

# ---------------------------------------------------------------------
# thin wrappers over the PHP engine
# ---------------------------------------------------------------------
cmd_encode() {
    # encode <namespace> <fixture> <file>  -> blob on stdout
    [ $# -eq 3 ] || die "Usage: micro_soc.sh encode namespace fixture file"
    [ -n "$SL_CANARY_KEY" ] || die "SL_CANARY_KEY not set"
    php "$CANARY_PHP" encode "$1" "$2" "$3"
}

cmd_verify() {
    # verify <namespace> <fixture> <file>  -> ADMIT/REJECT
    [ $# -eq 3 ] || die "Usage: micro_soc.sh verify namespace fixture file"
    [ -n "$SL_CANARY_KEY" ] || die "SL_CANARY_KEY not set"
    php "$CANARY_PHP" verify "$1" "$2" "$3"
}

# ---------------------------------------------------------------------
# demo / self-test (mirrors the Python demo)
# ---------------------------------------------------------------------
demo() {
    need_cmd php; need_cmd sha256sum; need_cmd od; need_cmd dd; need_cmd awk
    DEMO_STATE=$(mktemp -d "${TMPDIR:-/tmp}/micro-soc-demo.XXXXXX")
    SOC_STATE="$DEMO_STATE"
    export SOC_STATE
    KEY=$(printf '%s' "micro-soc-demo-key" | sha256sum | cut -d' ' -f1)
    ATTACKER=$(printf '%s' "attacker-key" | sha256sum | cut -d' ' -f1)
    export SL_CANARY_KEY="$KEY"
    DEMO_DIR="$DEMO_STATE/work"
    mkdir -p "$DEMO_DIR"

    step() {
        # $1=label ; rest of output is the submit result (verdict + alerts)
        label=$1; shift
        out=$("$@" 2>&1)
        verdict=$(printf '%s\n' "$out" | grep -E '^(ACCEPT|REJECT/)' | head -1)
        printf '  %-38s %s\n' "$label" "${verdict:-?}"
        printf '%s\n' "$out" | grep '"rule"' | while IFS= read -r l; do
            sev=$(printf '%s' "$l" | sed -n 's/.*"severity":"\([^"]*\)".*/\1/p')
            rule=$(printf '%s' "$l" | sed -n 's/.*"rule":"\([^"]*\)".*/\1/p')
            name=$(printf '%s' "$l" | sed -n 's/.*"name":"\([^"]*\)".*/\1/p')
            printf '       -> [%s] %s %s\n' "$sev" "$rule" "$name"
        done
    }

    printf 'MICRO-SOC INGEST\n----------------------------------------------------------------------\n'
    printf 'payload-alpha' > "$DEMO_DIR/payload.bin"
    php "$CANARY_PHP" encode prod fix-001 "$DEMO_DIR/payload.bin" > "$DEMO_DIR/good.bin"

    step "legit blob" "$0" submit prod fix-001 "$DEMO_DIR/good.bin" node-a

    # bit-flip tamper (last byte)
    SZ=$(wc -c < "$DEMO_DIR/good.bin" | tr -d ' ')
    LAST=$(dd if="$DEMO_DIR/good.bin" bs=1 skip=$((SZ-1)) count=1 2>/dev/null | od -An -tu1 | tr -d ' ')
    NEW=$((LAST ^ 1))
    ( head -c $((SZ-1)) "$DEMO_DIR/good.bin"; printf "\\$(printf '%03o' "$NEW")" ) > "$DEMO_DIR/tampered.bin"
    step "bit-flip tamper" "$0" submit prod fix-001 "$DEMO_DIR/tampered.bin" node-b

    head -c 10 "$DEMO_DIR/good.bin" > "$DEMO_DIR/trunc.bin"
    step "truncated frame" "$0" submit prod fix-001 "$DEMO_DIR/trunc.bin" node-c

    ( printf 'SLENC002'; dd if="$DEMO_DIR/good.bin" bs=1 skip=8 2>/dev/null ) > "$DEMO_DIR/badmagic.bin"
    step "bad magic" "$0" submit prod fix-001 "$DEMO_DIR/badmagic.bin" node-d

    # version downgrade: rebuild header with version 2
    MARKER=$(dd if="$DEMO_DIR/good.bin" bs=1 skip=12 count=16 2>/dev/null)
    LEN=$(dd if="$DEMO_DIR/good.bin" bs=1 skip=28 count=4 2>/dev/null)
    ( printf 'SLENC001\0\0\0\2'; printf '%s' "$MARKER"; printf '%s' "$LEN"; dd if="$DEMO_DIR/good.bin" bs=1 skip=32 2>/dev/null ) > "$DEMO_DIR/downgrade.bin"
    step "version downgrade" "$0" submit prod fix-001 "$DEMO_DIR/downgrade.bin" node-e

    SL_CANARY_KEY="$ATTACKER" php "$CANARY_PHP" encode prod fix-001 "$DEMO_DIR/payload.bin" > "$DEMO_DIR/wrongkey.bin"
    step "wrong key" "$0" submit prod fix-001 "$DEMO_DIR/wrongkey.bin" node-f

    step "replay of legit blob" "$0" submit prod fix-001 "$DEMO_DIR/good.bin" node-g

    step "namespace substitution" "$0" submit staging fix-001 "$DEMO_DIR/good.bin" node-h

    i=1
    while [ "$i" -le 5 ]; do
        head -c 40 /dev/zero > "$DEMO_DIR/garbage.bin"
        step "brute-force burst #$i" "$0" submit prod fix-001 "$DEMO_DIR/garbage.bin" node-z
        i=$((i + 1))
    done

    printf '\n'
    "$0" report

    # self-test assertions (mirror the Python demo, with one correction:
    # the Python demo asserts accepted==1, but its own submit() counts
    # every OK blob as accepted, and the replay IS accepted (valid blob,
    # SOC-002 alert fires alongside). legit + replay = 2 accepted.)
    fail=0
    php "$CANARY_PHP" verify prod fix-001 "$DEMO_DIR/good.bin" | grep -q ADMIT || { printf 'self-test FAIL: good blob not admitted\n'; fail=1; }
    [ "$(counter_get accepted)" = "2" ] || { printf 'self-test FAIL: accepted=%s want 2\n' "$(counter_get accepted)"; fail=1; }
    grep -q '"rule":"SOC-003"' "$SOC_STATE/alerts.jsonl" || { printf 'self-test FAIL: no SOC-003\n'; fail=1; }
    grep -q '"rule":"SOC-004"' "$SOC_STATE/alerts.jsonl" || { printf 'self-test FAIL: no SOC-004\n'; fail=1; }
    if [ "$fail" -eq 0 ]; then printf 'self-test: OK\n'; else printf 'self-test: FAILED\n'; fi
    rm -rf "$DEMO_STATE"
    [ "$fail" -eq 0 ]
}

# ---------------------------------------------------------------------
# dispatch
# ---------------------------------------------------------------------
need_cmd php; need_cmd sha256sum; need_cmd od; need_cmd dd; need_cmd awk; need_cmd grep; need_cmd cut; need_cmd wc; need_cmd head; need_cmd tail
[ -f "$CANARY_PHP" ] || die "canary.php not found: $CANARY_PHP"

case ${1:-} in
    submit)   shift; [ $# -ge 3 ] || die "Usage: micro_soc.sh submit namespace fixture blobfile [source]"; submit "$@" ;;
    report)   report ;;
    snapshot) snapshot ;;
    export)   shift; [ $# -eq 1 ] || die "Usage: micro_soc.sh export path"; state_init; cp "$SOC_STATE/alerts.jsonl" "$1" ;;
    encode)   shift; cmd_encode "$@" ;;
    verify)   shift; cmd_verify "$@" ;;
    demo)     demo ;;
    *)        die "Usage: micro_soc.sh submit|report|snapshot|export|encode|verify|demo" ;;
esac
