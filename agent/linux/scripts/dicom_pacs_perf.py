#!/usr/bin/env python3
"""
dicom_pacs_perf.py
------------------
Measure DICOM C-ECHO response time using echoscu.

Arguments:
 1: IP address
 2: Port number
 3: Calling AET
 4: Called AEC
 5: Timeout seconds

Returns:
 float (seconds) on success
 negative value on failure
  -1 : echoscu timeout
  -2 : association error
  -3 : other echoscu failure
  -9 : invalid arguments

Usage:
 python3 dicom_pacs_perf.py <ip> <port> <aet> <aec> <timeout>
"""

import sys
import subprocess
import time


def usage():
    print("Usage: dicom_pacs_perf.py <ip> <port> <aet> <aec> <timeout>")
    sys.exit(0)


def main():
    # Help message
    if len(sys.argv) == 2 and sys.argv[1] in ("-h", "--help"):
        usage()

    # Argument check
    if len(sys.argv) != 6:
        print("-9")
        usage()

    ip = sys.argv[1]
    port = sys.argv[2]
    aet = sys.argv[3]
    aec = sys.argv[4]
    timeout = sys.argv[5]

    ECHOSCU = "/usr/bin/echoscu"
    cmd = [
        ECHOSCU,
        "-to", timeout,
        "-aet", aet,
        "-aec", aec,
        ip, port,
    ]

    start = time.time()
    proc = subprocess.run(cmd, stdout=subprocess.DEVNULL, stderr=subprocess.PIPE)
    end = time.time()
    elapsed = end - start

    # Check return code
    if proc.returncode != 0:
        err = proc.stderr.decode("utf-8", errors="ignore")
        if "No response from peer" in err:
            print("-1")  # timeout
        elif "Association" in err:
            print("-2")  # AET/AEC or association error
        else:
            print("-3")  # other error
        sys.exit(0)

    # Success
    print(f"{elapsed:.3f}")
    sys.exit(0)


if __name__ == "__main__":
    main()
    