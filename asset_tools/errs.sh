#!/bin/bash
# unique script errors with the first line of ours
grep -A1 "SCRIPT ERROR\|^ERROR" /tmp/o_$1.txt | grep -v "^--" | paste - - | sort | uniq -c | sort -rn | head -${2:-25}
