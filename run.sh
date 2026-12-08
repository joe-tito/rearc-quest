#!/bin/sh
cd "$LAMBDA_TASK_ROOT" || exit 1
exec node src/000.js
