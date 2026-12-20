# CHANGELOG

<!-- mtoc-start -->

- [Unreleased](#unreleased)
- [v2.0.0](#v200)

<!-- mtoc-end -->

## Unreleased

- Allow `-i` to use an IFTTT-specific key file.

## v2.0.0

- Read endpoint and key settings from XDG and `/etc` `.env` config files.
- Add `-i` to send directly to IFTTT when a custom endpoint is configured.
- Read a generic key from the XDG `iftttnotify/key` config file.
- Support configurable IFTTT-compatible Webhooks endpoint templates.
- Import `iftttnotify` into remutils.
