#!/bin/bash
# Wrapper script for Zabbix UserParameter.
# Executes the Python DICOM C-ECHO performance script.

PYTHON="/usr/bin/python3"
SCRIPT="/opt/zabbix/scripts/dicom_pacs_perf.py"  # CHANGE ME

# Pass-through all arguments to Python
$PYTHON $SCRIPT "$@"
exit $?
