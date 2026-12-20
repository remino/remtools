#!/usr/bin/env bats

setup() {

	IFTTTNOTIFY="$BATS_TEST_DIRNAME/../iftttnotify"
	export XDG_CONFIG_HOME="$BATS_TEST_TMPDIR/config"
	MOCK_BIN="$BATS_TEST_TMPDIR/bin"
	mkdir -p "$MOCK_BIN"
	cat >"$MOCK_BIN/curl" <<'CURL'
#!/bin/sh
printf '<%s>\n' "$@" > "$CURL_ARGS_FILE"
printf 'Congratulations'
CURL
	chmod +x "$MOCK_BIN/curl"
	TEST_PATH="$MOCK_BIN:/opt/homebrew/bin:/usr/bin:/bin"
}

@test "reports its version" {

	run "$IFTTTNOTIFY" -v

	[ "$status" -eq 0 ]
	[ "$output" = 'iftttnotify 2.0.0' ]
}

@test "shows help without requiring an IFTTT key" {

	run "$IFTTTNOTIFY" -h

	[ "$status" -eq 0 ]
	[[ "$output" == *'Send notification to an IFTTT-compatible Webhooks endpoint'* ]]
}

@test "requires a key before sending a notification" {

	run env -u IFTTTNOTIFY_KEY -u IFTTT_WEBHOOKS_KEY HOME="$BATS_TEST_TMPDIR" "$IFTTTNOTIFY" 'hello'

	[ "$status" -eq 18 ]
	[[ "$output" == *'Missing key.'* ]]
}

@test "uses the default IFTTT endpoint and generic key" {
	run env HOME="$BATS_TEST_TMPDIR" PATH="$TEST_PATH" CURL_ARGS_FILE="$BATS_TEST_TMPDIR/curl-args" IFTTTNOTIFY_KEY='relay-key' "$IFTTTNOTIFY" 'hello' 'world'

	[ "$status" -eq 0 ]
	grep -F '<https://maker.ifttt.com/trigger/notify/with/key/relay-key>' "$BATS_TEST_TMPDIR/curl-args"
	grep -F '"value1":"hello"' "$BATS_TEST_TMPDIR/curl-args"
	grep -F '"value2":"world"' "$BATS_TEST_TMPDIR/curl-args"
	grep -F '"value3":""' "$BATS_TEST_TMPDIR/curl-args"
}

@test "uses an environment endpoint and URL-encodes event and key" {
	run env HOME="$BATS_TEST_TMPDIR" PATH="$TEST_PATH" CURL_ARGS_FILE="$BATS_TEST_TMPDIR/curl-args" IFTTTNOTIFY_KEY='sub/key' IFTTTNOTIFY_ENDPOINT='https://corisu.net/notify/{key}/{event}' "$IFTTTNOTIFY" -e 'hello world' 'message'

	[ "$status" -eq 0 ]
	grep -F '<https://corisu.net/notify/sub%2Fkey/hello%20world>' "$BATS_TEST_TMPDIR/curl-args"
}

@test "loads endpoint and key from XDG env config and environment takes precedence" {
	mkdir -p "$BATS_TEST_TMPDIR/config/iftttnotify"
	cat >"$BATS_TEST_TMPDIR/config/iftttnotify/config" <<'CONFIG'
IFTTTNOTIFY_ENDPOINT='https://config.example/notify/{key}/{event}'
IFTTTNOTIFY_KEY='config-key'
CONFIG
	run env -u IFTTTNOTIFY_KEY -u IFTTT_WEBHOOKS_KEY HOME="$BATS_TEST_TMPDIR" XDG_CONFIG_HOME="$BATS_TEST_TMPDIR/config" PATH="$TEST_PATH" CURL_ARGS_FILE="$BATS_TEST_TMPDIR/curl-args" "$IFTTTNOTIFY" 'hello'

	[ "$status" -eq 0 ]
	grep -F '<https://config.example/notify/config-key/notify>' "$BATS_TEST_TMPDIR/curl-args"

	run env -u IFTTTNOTIFY_KEY -u IFTTT_WEBHOOKS_KEY HOME="$BATS_TEST_TMPDIR" XDG_CONFIG_HOME="$BATS_TEST_TMPDIR/config" PATH="$TEST_PATH" CURL_ARGS_FILE="$BATS_TEST_TMPDIR/curl-args" IFTTTNOTIFY_ENDPOINT='https://env.example/trigger/{event}/with/key/{key}' "$IFTTTNOTIFY" 'hello'

	[ "$status" -eq 0 ]
	grep -F '<https://env.example/trigger/notify/with/key/config-key>' "$BATS_TEST_TMPDIR/curl-args"
}

@test "ignores the removed endpoint-only config file" {
	mkdir -p "$BATS_TEST_TMPDIR/config/iftttnotify"
	printf '%s\n' 'https://old.example/{key}/{event}' >"$BATS_TEST_TMPDIR/config/iftttnotify/endpoint"
	run env -u IFTTTNOTIFY_ENDPOINT HOME="$BATS_TEST_TMPDIR" XDG_CONFIG_HOME="$BATS_TEST_TMPDIR/config" PATH="$TEST_PATH" CURL_ARGS_FILE="$BATS_TEST_TMPDIR/curl-args" IFTTTNOTIFY_KEY='key' "$IFTTTNOTIFY" 'hello'

	[ "$status" -eq 0 ]
	grep -F '<https://maker.ifttt.com/trigger/notify/with/key/key>' "$BATS_TEST_TMPDIR/curl-args"
}

@test "supports the legacy key environment variable" {
	run env HOME="$BATS_TEST_TMPDIR" PATH="$TEST_PATH" CURL_ARGS_FILE="$BATS_TEST_TMPDIR/curl-args" IFTTT_WEBHOOKS_KEY='legacy-key' "$IFTTTNOTIFY" 'hello'

	[ "$status" -eq 0 ]
	grep -F '<https://maker.ifttt.com/trigger/notify/with/key/legacy-key>' "$BATS_TEST_TMPDIR/curl-args"
}

@test "reads a key from the XDG iftttnotify config directory" {
	mkdir -p "$BATS_TEST_TMPDIR/config/iftttnotify"
	printf '%s\n' 'config-key' >"$BATS_TEST_TMPDIR/config/iftttnotify/key"
	run env -u IFTTTNOTIFY_KEY -u IFTTT_WEBHOOKS_KEY HOME="$BATS_TEST_TMPDIR" XDG_CONFIG_HOME="$BATS_TEST_TMPDIR/config" PATH="$TEST_PATH" CURL_ARGS_FILE="$BATS_TEST_TMPDIR/curl-args" "$IFTTTNOTIFY" 'hello'

	[ "$status" -eq 0 ]
	grep -F '<https://maker.ifttt.com/trigger/notify/with/key/config-key>' "$BATS_TEST_TMPDIR/curl-args"
}

@test "standalone key file overrides the key in env config" {
	mkdir -p "$BATS_TEST_TMPDIR/config/iftttnotify"
	printf '%s\n' "IFTTTNOTIFY_KEY='config-key'" >"$BATS_TEST_TMPDIR/config/iftttnotify/config"
	printf '%s\n' 'file-key' >"$BATS_TEST_TMPDIR/config/iftttnotify/key"
	run env -u IFTTTNOTIFY_KEY -u IFTTT_WEBHOOKS_KEY HOME="$BATS_TEST_TMPDIR" XDG_CONFIG_HOME="$BATS_TEST_TMPDIR/config" PATH="$TEST_PATH" CURL_ARGS_FILE="$BATS_TEST_TMPDIR/curl-args" "$IFTTTNOTIFY" 'hello'

	[ "$status" -eq 0 ]
	grep -F '<https://maker.ifttt.com/trigger/notify/with/key/file-key>' "$BATS_TEST_TMPDIR/curl-args"
}

@test "-i ignores a configured custom endpoint" {
	run env HOME="$BATS_TEST_TMPDIR" PATH="$TEST_PATH" CURL_ARGS_FILE="$BATS_TEST_TMPDIR/curl-args" IFTTTNOTIFY_KEY='key' IFTTTNOTIFY_ENDPOINT='https://custom.example/{key}/{event}' "$IFTTTNOTIFY" -i -e deploy 'hello'

	[ "$status" -eq 0 ]
	grep -F '<https://maker.ifttt.com/trigger/deploy/with/key/key>' "$BATS_TEST_TMPDIR/curl-args"
}

@test "-i key file overrides the regular key" {
	mkdir -p "$BATS_TEST_TMPDIR/config/iftttnotify"
	printf '%s\n' 'ifttt-key' >"$BATS_TEST_TMPDIR/config/iftttnotify/key-ifttt"
	run env HOME="$BATS_TEST_TMPDIR" XDG_CONFIG_HOME="$BATS_TEST_TMPDIR/config" PATH="$TEST_PATH" CURL_ARGS_FILE="$BATS_TEST_TMPDIR/curl-args" IFTTTNOTIFY_KEY='relay-key' "$IFTTTNOTIFY" -i 'hello'

	[ "$status" -eq 0 ]
	grep -F '<https://maker.ifttt.com/trigger/notify/with/key/ifttt-key>' "$BATS_TEST_TMPDIR/curl-args"
}

@test "-i can send using only the IFTTT-specific key file" {
	mkdir -p "$BATS_TEST_TMPDIR/config/iftttnotify"
	printf '%s\n' 'ifttt-key' >"$BATS_TEST_TMPDIR/config/iftttnotify/key-ifttt"
	run env -u IFTTTNOTIFY_KEY -u IFTTT_WEBHOOKS_KEY HOME="$BATS_TEST_TMPDIR" XDG_CONFIG_HOME="$BATS_TEST_TMPDIR/config" PATH="$TEST_PATH" CURL_ARGS_FILE="$BATS_TEST_TMPDIR/curl-args" "$IFTTTNOTIFY" -i 'hello'

	[ "$status" -eq 0 ]
	grep -F '<https://maker.ifttt.com/trigger/notify/with/key/ifttt-key>' "$BATS_TEST_TMPDIR/curl-args"
}
