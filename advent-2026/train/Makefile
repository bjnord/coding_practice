FILES = mix.exs test/test_helper.exs \
	config/config.exs config/dev.exs \
	lib/train.ex test/train_test.exs \
	lib/train/grid.ex test/train/grid_test.exs \
	lib/train/cli.ex test/train/cli_test.exs

.PHONY: test check doc console clean

#test: export PROPCHECK_VERBOSE=1
#test: export PROPCHECK_DETECT_EXCEPTIONS=0
test:
	@if [ -f _build/propcheck.ctex ]; then \
		( MIX_ENV=test mix propcheck.clean ); \
	fi
	mix test

check:
	mix dialyzer

doc:
	mix docs

console:
	iex -S mix

clean:
	rm -rf _build $(BIN) doc log/*.log
