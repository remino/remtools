#!/usr/bin/env bats

load helpers

@test "neonoir writes graded copy next to input" {
	_make_fake_video_tools

	run env PATH="$FAKE_BIN:$PATH" VIDMOD_TOOL_LOG="$TOOL_LOG" "$BATS_TEST_DIRNAME/../vidmod" neonoir "$INPUT_FILE"

	[ "$status" -eq 0 ]
	[ "$output" = "<= $INPUT_FILE"$'\n'"=> $OUTPUT_DIR/source-neonoir.mov" ]
	[[ "$(cat "$TOOL_LOG")" == *"<-filter_complex>"* ]]
	[[ "$(cat "$TOOL_LOG")" == *"blend=all_mode=screen"* ]]
	[[ "$(cat "$TOOL_LOG")" == *"<-crf> <16>"* ]]
}

@test "neonoir shows help" {
	run "$BATS_TEST_DIRNAME/../vidmod" neonoir -h

	[ "$status" -eq 0 ]
	[[ "$output" == *"USAGE: vidmod neonoir"* ]]
}
