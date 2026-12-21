#!/usr/bin/env bash

set -euo pipefail

if ! command -v actionlint >/dev/null 2>&1; then
	echo 'actionlint is not installed, install it first, see https://github.com/rhysd/actionlint' >&2
	exit 1
fi

actionlint --version
actionlint -color

if command -v shellcheck >/dev/null 2>&1; then
	echo 'shellcheck is installed, actionlint will lint embedded run steps with it'
fi
