# rapid-mlx test script
This folder contains a smoke-test script for validating a local `rapid-mlx` installation.

## Prerequisites
- `rapid-mlx` must be installed in `.venv-rapid-mlx`
- Network access is required for first-time model downloads

## Run the test
```bash
./test-rapid-mlx.sh
```

This starts a local server, waits for readiness, and sends a chat completion request.

## Faster startup example
Use a smaller model alias for quicker verification:

```bash
./test-rapid-mlx.sh qwen3.5-4b
```

## Optional environment variables
- `PORT` (default: `8000`)
- `LOG_FILE` (default: `/tmp/rapid-mlx.log`)
- `READY_TIMEOUT` (default: `180`, seconds)
- `TAIL_LINES` (default: `80`)

Example with overrides:

```bash
READY_TIMEOUT=600 LOG_FILE=/tmp/rapid-mlx-test.log ./test-rapid-mlx.sh qwen3.5-4b
```

## Failure diagnostics
If startup or inference fails, the script prints a clear error and the last lines of the log file to help diagnose issues.
