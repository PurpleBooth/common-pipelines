.PHONY: specdown actionlint test

specdown:
	specdown --version

actionlint:
	./test.sh

test: actionlint
