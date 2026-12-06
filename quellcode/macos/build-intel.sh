#!/bin/bash
# Baut die Intel-Version (x86_64), auch auf einem Apple-Silicon-Mac.
exec "$(dirname "$0")/build.sh" x86_64
