.PHONY: intl build-runner gen clean

intl:
	dart run intl_utils:generate

build-runner:
	dart run build_runner build

gen: intl build-runner

clean:
	dart run build_runner clean
