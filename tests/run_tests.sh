#!/bin/bash
# Unit test runner for Cerberus X modules
# Compiles and runs all test_*.cxs files in tests/unit/

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_DIR="$(dirname "$SCRIPT_DIR")"
TRANSCC="$REPO_DIR/bin/transcc_linux"
TEST_DIR="$SCRIPT_DIR/unit"

TOTAL_SUITES=0
PASSED_SUITES=0
FAILED_SUITES=0
FAILED_NAMES=""

echo "====================================="
echo "  Cerberus X Unit Test Runner"
echo "====================================="
echo ""

if [ ! -x "$TRANSCC" ]; then
    echo "ERROR: transcc not found at $TRANSCC"
    echo "Build transcc first: g++ -O2 -o bin/transcc_linux src/transcc/transcc.build/cpptool/main.cpp -lpthread -ldl"
    exit 1
fi

for test_file in "$TEST_DIR"/test_*.cxs; do
    if [ ! -f "$test_file" ]; then
        continue
    fi
    
    test_name=$(basename "$test_file" .cxs)
    TOTAL_SUITES=$((TOTAL_SUITES + 1))
    
    echo "--- Running: $test_name ---"
    
    # Compile
    "$TRANSCC" -target=C++_Tool -config=release -build "$test_file" > /tmp/transcc_output_$test_name.txt 2>&1
    compile_result=$?
    
    if [ $compile_result -ne 0 ]; then
        echo "  COMPILE ERROR in $test_name"
        cat /tmp/transcc_output_$test_name.txt
        FAILED_SUITES=$((FAILED_SUITES + 1))
        FAILED_NAMES="$FAILED_NAMES $test_name(compile)"
        echo ""
        continue
    fi
    
    # Find the built executable
    build_dir=$(find "$(dirname "$test_file")" -name "${test_name}.build*" -type d 2>/dev/null | head -1)
    if [ -z "$build_dir" ]; then
        build_dir=$(find /tmp -name "${test_name}.build*" -type d 2>/dev/null | head -1)
    fi
    
    executable=$(find "$build_dir" -name "main_linux" -type f 2>/dev/null | head -1)
    
    if [ -z "$executable" ]; then
        echo "  ERROR: Could not find built executable for $test_name"
        FAILED_SUITES=$((FAILED_SUITES + 1))
        FAILED_NAMES="$FAILED_NAMES $test_name(missing-exe)"
        echo ""
        continue
    fi
    
    # Run
    output=$("$executable" 2>&1)
    run_result=$?
    
    echo "$output"
    
    if [ $run_result -ne 0 ]; then
        FAILED_SUITES=$((FAILED_SUITES + 1))
        FAILED_NAMES="$FAILED_NAMES $test_name"
    else
        PASSED_SUITES=$((PASSED_SUITES + 1))
    fi
    
    echo ""
done

echo "====================================="
echo "  Test Suite Summary"
echo "====================================="
echo "Total suites: $TOTAL_SUITES"
echo "Passed:       $PASSED_SUITES"
echo "Failed:       $FAILED_SUITES"

if [ $FAILED_SUITES -gt 0 ]; then
    echo "Failed tests: $FAILED_NAMES"
    exit 1
fi

echo "All tests passed!"
exit 0
