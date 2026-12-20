# iftttnotify

Send notifications to IFTTT-compatible Webhooks endpoints from the command line.

- <https://remino.net/iftttnotify/>
- [Source code](https://github.com/remino/remtools/tree/main/iftttnotify)

2026 Rémino Rem <https://remino.net/>

---

<!-- mtoc-start -->

- [Installation](#installation)
- [Configuration](#configuration)
- [Usage](#usage)

<!-- mtoc-end -->

## Installation

```sh
brew install remino/remino/iftttnotify
```

Or run it directly from a clone:

```sh
git clone git@github.com:remino/remtools.git
cd remtools/iftttnotify
./iftttnotify -h
```

## Configuration

Create a Webhooks applet in IFTTT and copy its key from the
[Webhooks settings page](https://ifttt.com/services/maker_webhooks/settings).
Set the key for one command or save it in `~/.ifttt-webhooks-key`:

```sh
export IFTTT_WEBHOOKS_KEY='your-key'
```

`IFTTTNOTIFY_KEY` is the generic environment variable for any configured
endpoint. When both key variables are set, it takes precedence;
`IFTTT_WEBHOOKS_KEY` remains supported for compatibility.

When neither environment variable is set, `iftttnotify` first reads the key from
`${XDG_CONFIG_HOME:-~/.config}/iftttnotify/key`, then `/etc/iftttnotify/key`.
Those separate key files take precedence over a key in the config file. If
neither exists, it checks `~/.ifttt-webhooks-key`,
`~/.config/ifttt-webhooks-key`, and `/etc/ifttt-webhooks-key`, in that order.
Keep these files private.

For direct IFTTT sends with `-i`, you can save the IFTTT key separately in
`${XDG_CONFIG_HOME:-~/.config}/iftttnotify/key-ifttt` or
`/etc/iftttnotify/key-ifttt`. When present, this key overrides the regular key
for `-i`; the regular key remains in use for configured endpoints.

Put supported environment variables in a `.env`-style config file at
`${XDG_CONFIG_HOME:-~/.config}/iftttnotify/config`. The system-wide fallback is
`/etc/iftttnotify/config`. Supported entries are `IFTTTNOTIFY_ENDPOINT`,
`IFTTTNOTIFY_KEY`, and `IFTTT_WEBHOOKS_KEY`. Process environment variables take
precedence over values in either config file; the XDG config file takes
precedence over the system file. The endpoint defaults to IFTTT and supports
`{key}` and `{event}` placeholders.

```sh
IFTTTNOTIFY_ENDPOINT='https://corisu.net/notify/{key}/{event}'
IFTTTNOTIFY_KEY='your-relay-subkey'
```

## Usage

Send up to three values to the default `notify` event:

```sh
iftttnotify 'Build complete' main success
```

Use `-e` to select another event, or `-r` for the `rich_notify` event:

```sh
iftttnotify -e deploy 'Production deployment complete'
iftttnotify -r 'A rich notification'
```

Use `-i` to send directly to IFTTT for one invocation, even when a custom
endpoint is configured:

```sh
iftttnotify -i 'Send directly to IFTTT'
```

Run `man iftttnotify` or `iftttnotify -h` for the full reference.
