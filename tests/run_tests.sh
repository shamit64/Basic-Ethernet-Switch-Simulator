#!/usr/bin/env bash
# Feeds scripted input to the simulator and checks its output.
# Usage: ./tests/run_tests.sh [path-to-binary]   (default: ./switch_simulator)
set -u
BIN="${1:-./switch_simulator}"
pass=0; fail=0

expect() {  # expect <name> <input> <text that must appear in the output>
    local out
    out=$(printf '%b' "$2" | timeout 5 "$BIN" 2>&1)
    if [[ $? -eq 124 ]]; then
        echo "FAIL  $1 (program hung)"; fail=$((fail+1)); return
    fi
    if grep -qF -- "$3" <<<"$out"; then
        echo "PASS  $1"; pass=$((pass+1))
    else
        echo "FAIL  $1 (missing: $3)"; fail=$((fail+1))
    fi
}

A=AA:AA:AA:00:00:01; B=BB:BB:BB:00:00:02; C=CC:CC:CC:00:00:03

expect "learns the source MAC"        "s\n$A\n$B\n1\nq\n"                         "Learned new MAC $A at Port 1"
expect "floods an unknown destination" "s\n$A\n$B\n1\nq\n"                         "Forwarding to Port 4"
expect "forwards a known destination"  "s\n$A\n$B\n1\ns\n$B\n$A\n2\nq\n"          "Forwarding frame from Port 2 to Port 1"
expect "drops same-port traffic"       "s\n$A\n$B\n1\ns\n$C\n$A\n1\nq\n"          "Destination on same port 1, frame dropped"
expect "floods a broadcast"            "s\n$A\nFF:FF:FF:FF:FF:FF\n2\nq\n"         "Broadcast frame from Port 2 to all ports except source"
expect "updates a moved MAC"           "s\n$A\n$B\n1\ns\n$A\n$B\n3\nq\n"          "Updated MAC $A at Port 3"
expect "shows the MAC table"           "s\n$A\n$B\n1\nm\nq\n"                      "$A	1"
expect "accepts lower-case MACs"       "s\naa:aa:aa:00:00:01\n$B\n1\nq\n"          "Learned new MAC $A at Port 1"
expect "rejects a malformed MAC"       "s\nAA:AA\nq\n"                             "Invalid MAC address, frame not sent"
expect "rejects port 9"                "s\n$A\n$B\n9\nq\n"                         "Invalid port, choose 1-4"
expect "rejects a non-numeric port"    "s\n$A\n$B\nx\nq\n"                         "Invalid port, choose 1-4"
expect "exits cleanly at end of input" "m\n"                                      "MAC Address Table"

echo "$pass passed, $fail failed"
[[ $fail -eq 0 ]]
