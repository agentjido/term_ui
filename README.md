# TermUI

[![Hex.pm](https://img.shields.io/hexpm/v/term_ui.svg?label=hex%20stable)](https://hex.pm/packages/term_ui)
[![HexDocs](https://img.shields.io/badge/hex-docs%202.0.0--rc.2-green.svg)](https://hexdocs.pm/term_ui/2.0.0-rc.2/)
[![CI](https://github.com/agentjido/term_ui/actions/workflows/ci.yml/badge.svg)](https://github.com/agentjido/term_ui/actions/workflows/ci.yml)
[![License](https://img.shields.io/hexpm/l/term_ui.svg)](https://github.com/agentjido/term_ui/blob/main/LICENSE)
[![Ecosystem](https://img.shields.io/badge/ecosystem-jido.run-0ea5e9.svg)](https://jido.run/ecosystem)
[![Discord](https://img.shields.io/badge/discord-join-5865F2.svg?logo=discord&logoColor=white)](https://jido.run/discord)

TermUI is an Elixir terminal UI runtime for developers building interactive
terminal applications, such as dashboards, consoles, and developer tools. Doing
it by hand means managing raw mode, escape sequences, key parsing, resizes, and
crash cleanup. TermUI runs your application as pure Elm-style functions and owns
the terminal for you, locally, over SSH, or in a browser.

TermUI is a standalone library and does not require Jido; Jido Console uses it
as its terminal runtime. [Documentation](https://hexdocs.pm/term_ui/2.0.0-rc.2/) · [Jido ecosystem](https://jido.run/ecosystem)

> **Status:** This README documents 2.0.0-rc.2, a release candidate for
> evaluation. APIs can change before 2.0.0, which breaks compatibility with 1.x.
> Applications written for 1.x should stay on [1.0.0](https://hexdocs.pm/term_ui/1.0.0/)
> until they follow the [migration guide](https://hexdocs.pm/term_ui/2.0.0-rc.2/migration-2-0.html).

## Why TermUI?

A terminal program that reads keys and redraws the screen usually mixes state,
input parsing, terminal writes, and cleanup in one loop that needs a terminal to
test, and a crash can leave the shell in raw mode. With TermUI, your application
is four pure callbacks over plain data, and one backend owner reads input, draws
complete frames, and restores the terminal on every exit path.

- **Tests without a terminal.** A deterministic backend captures every frame.
  See [Test an application without a terminal](#test-an-application-without-a-terminal).
- **Reusable widgets you own.** Widgets are pure values in your state, not
  processes. See [Pick from a list with a widget](#pick-from-a-list-with-a-widget).
- **A UI that keeps responding.** Slow work runs outside the runtime and comes
  back as a message. See [Load data without freezing the UI](#load-data-without-freezing-the-ui).
- **Layout and rich text.** Place Markdown, diffs, and other widgets in
  computed panes. See [Show Markdown and a diff side by side](#show-markdown-and-a-diff-side-by-side).
- **One application, several hosts.** The same module runs in a local terminal,
  an SSH session, or a browser. See [Serve the application over SSH](#serve-the-application-over-ssh).

## Requirements

- Elixir 1.18.4 or later and Erlang/OTP 28 or later, and a real terminal for
  interactive runs.
- Optional: `make` and a C compiler for the small NIF that gives the local raw
  backend complete control-key input. Without them, TermUI uses pure BEAM code.

## Installation

Add the release candidate to `deps/0` in `mix.exs`. Prereleases are pinned
exactly:

```elixir
def deps do
  [
    {:term_ui, "== 2.0.0-rc.2"}
  ]
end
```

Run `mix deps.get`, then `mix compile`. When `make` and a C compiler are
present, the first compile builds the optional NIF; set
`TERM_UI_TTY_NIF=disabled` to skip it.

`mix deps.get` reports advisories for MDEx 0.13, which this release requires.
They affect MDEx's Slack and Quill Delta output; TermUI only parses Markdown
with `MDEx.parse_document/1`. The first compile also prints deprecation and
module redefinition warnings from MDEx's own dependencies. They don't stop the
build.

## Quick start

This counter starts full screen, changes its count with the arrow keys, and
quits with Q. It needs no other setup. Save it as `counter.exs` in your project
and run `mix run counter.exs` from a terminal.

```elixir
defmodule Counter do
  use TermUI.Elm

  alias TermUI.{Command, Event, Frame, Style}

  def init(opts), do: %{count: 0, size: Keyword.fetch!(opts, :dimensions)}

  def event_to_msg(%Event.Key{key: :up}, _state), do: {:msg, :increment}
  def event_to_msg(%Event.Key{key: :down}, _state), do: {:msg, :decrement}
  def event_to_msg(%Event.Text{text: text}, _state) when text in ["q", "Q"], do: {:msg, :quit}
  def event_to_msg(%Event.Resize{width: w, height: h}, _state), do: {:msg, {:resize, {w, h}}}
  def event_to_msg(_event, _state), do: :ignore

  def update(:increment, state), do: %{state | count: state.count + 1}
  def update(:decrement, state), do: %{state | count: state.count - 1}
  def update({:resize, size}, state), do: %{state | size: size}
  def update(:quit, state), do: {state, [Command.shutdown()]}

  def view(%{count: count, size: {width, height}}) do
    title = Style.new(fg: :cyan, attrs: [:bold])

    Frame.from_rows(
      [[{"Counter", title}], "", "Count: #{count}", "", "Up/Down: change  Q: quit"],
      width,
      height
    )
  end
end

result = TermUI.run(Counter)
IO.puts("TermUI.run returned #{inspect(result)}")
```

The screen shows a cyan `Counter` heading, `Count: 0`, and the key help. Up
adds one and Down subtracts one; resize the window and the frame follows. Press
Q and the screen, cursor, and line editing return to normal, then the script
prints `TermUI.run returned :ok`.

## How an event becomes a frame

TermUI runs one application module in one runtime process. Every input takes
the same path:

```text
key, paste, mouse, resize, or focus input
  -> backend owner: parses bytes into a TermUI.Event
  -> runtime: event_to_msg/2 turns the event into a message, or :ignore
  -> runtime: update/2 returns the next state and any commands
  -> runtime: runs commands (timers, async work, sends, clipboard, shutdown)
  -> runtime: view/1 renders one complete TermUI.Frame
  -> backend owner: writes only the cells that changed since the last frame
```

The pieces:

- **Application**: a module that uses `TermUI.Elm`. `init/1`,
  `event_to_msg/2`, `update/2`, and `view/1` are pure. `init/1` receives
  `:dimensions` as `{columns, rows}`. Optional `handle_info/2` turns ordinary
  process messages into state changes, and `terminate/2` receives the stop
  reason after the terminal is restored.
- **Event**: normalized input. Printable characters arrive as `Event.Text`;
  named and modified keys such as Up or Ctrl+C arrive as `Event.Key`. Paste,
  mouse, resize, and focus have their own structs.
- **Command**: a request for an effect, returned as data from `update/2` or
  `init/1`: `message/1`, `send/2`, `timer/2`, `async/2`, `shutdown/1`, and
  clipboard copy through `TermUI.Clipboard`.
- **Frame**: the complete screen as a sparse grid of styled cells, with an
  optional one-based `{column, row}` cursor. It clips content and handles wide
  characters such as CJK text and emoji.
- **Widget**: plain state with `init/1`, `update/2`, and `view/2`. Your
  application stores it and places its frame with `Frame.overlay/4`.
- **Backend**: the one owner of terminal input, output, size, capabilities, and
  cleanup. It is local raw or TTY mode, an SSH session, a browser session, or a
  test backend.

`update/2` returns the new state, `{new_state, commands}`, or `:noreply` to
keep the current state. Any two-element tuple whose second element is a list
is read as `{state, commands}`, so if your state itself has that shape, such as
`{:items, ["a"]}`, return `{state, []}`. The same rule applies to `init/1`.

Your application owns its state, its widgets' state, and the decision to run
an effect. TermUI owns update order, frame timing, command execution, terminal
modes, and shutdown. On a shutdown command, a crash in a callback, or a backend
failure, the runtime renders the newest state if it can, stops effect
processes, and restores the terminal before `terminate/2` runs. The
[Architecture guide](https://hexdocs.pm/term_ui/2.0.0-rc.2/architecture.html)
describes each boundary and the shutdown order.

## Backends and platforms

The `:backend` option of `TermUI.run/2` and `TermUI.start_link/2` selects the
host. Your application module stays the same across all of them.

| Host | How to select it | What it needs |
| --- | --- | --- |
| Local terminal | `:auto` (default) tries `:raw`, then falls back to `:tty` | A terminal. Raw mode uses OTP 28 terminal support. |
| Local TTY | `:tty` | Any terminal, including one inside IEx. No NIF. |
| SSH session | `TermUI.Backend.SSH.Channel` as an OTP `:ssh` daemon's `:ssh_cli` | An SSH daemon your application configures. |
| Browser | `TermUI.WebBackend` with the shipped `priv/web` client | A WebSocket host your application runs. |
| Tests | `TermUI.Test.DeterministicBackend` | Nothing. No terminal I/O. |
| Embedded shell | `TermUI.TerminalSession` inside any host | `{:ghostty, "== 0.5.0"}`, on GNU Linux x86_64 or ARM64, or macOS ARM64. |

CI for 2.0.0-rc.2 runs the full suite on Linux with Elixir 1.18.4, 1.19, and
1.20 on OTP 28 and Elixir 1.20 on OTP 29. It also runs on macOS and Windows
with Elixir 1.19 on OTP 28, with the NIF built and disabled, and checks a real
Windows console through ConPTY. Physical Windows Terminal and Mintty checks
are still open;
[Physical terminal checks](https://hexdocs.pm/term_ui/2.0.0-rc.2/terminal-checks.html)
records what was checked by hand and how to check your own terminal.

### The optional local TTY NIF

The NIF only gives the local raw backend complete control-key input. It never
loads for the TTY, SSH, browser, test, or custom backends. TermUI ships no
precompiled binaries; `TERM_UI_TTY_NIF` chooses how it is built:

- `auto` (default) builds the NIF when `make` and a C compiler are present, and
  otherwise uses the pure BEAM TTY fallback.
- `source` requires the build, and the error names each missing tool.
- `disabled` never builds it. Use it for SSH servers, tests, and
  `backend: :tty` installations.

## Examples

Each example runs against 2.0.0-rc.2 with no network access or API key. Run
scripts from your project with `mix run <file>` in a terminal.

### Test an application without a terminal

`TermUI.Test.DeterministicBackend` runs the real runtime with a fixed size and
sends each complete frame to the test process. It writes nothing to the
terminal. Move the `Counter` module from the [Quick start](#quick-start) into
`lib/counter.ex`, without the last two lines, then save this as
`test/counter_test.exs` and run `mix test test/counter_test.exs`.

```elixir
defmodule CounterTest do
  use ExUnit.Case, async: true

  alias TermUI.{Event, Frame}
  alias TermUI.Test.DeterministicBackend

  test "Up adds one and Q stops the runtime cleanly" do
    backend = {DeterministicBackend, owner: self(), size: {6, 30}}
    {:ok, runtime} = TermUI.start_link(Counter, backend: backend)
    ref = Process.monitor(runtime)

    assert_receive {:backend, :draw, frame}
    assert Frame.row_text(frame, 3) =~ "Count: 0"

    :ok = DeterministicBackend.send_event(runtime, Event.key(:up))
    assert_receive {:backend, :draw, frame}
    assert Frame.row_text(frame, 3) =~ "Count: 1"

    :ok = DeterministicBackend.send_event(runtime, Event.text("q"))
    assert_receive {:backend, :shutdown, :normal}
    assert_receive {:DOWN, ^ref, :process, ^runtime, :normal}
  end
end
```

The test passes. The backend size is `{rows, columns}`, the terminal's order,
so the application sees `{30, 6}` as its `{columns, rows}`. The same backend
reports resizes, clipboard requests, and a final snapshot of every frame.
[Testing](https://hexdocs.pm/term_ui/2.0.0-rc.2/testing.html) covers waiting
for frames and checks that need a physical terminal.

### Pick from a list with a widget

A widget is a value in your state. Your `update/2` passes it events, and its
own update returns the new value plus messages, here `{:selected, item}` on
Enter. Your `view/1` places its frame. Save this as `picker.exs`.

```elixir
defmodule Picker do
  use TermUI.Elm

  alias TermUI.{Command, Event, Frame}
  alias TermUI.Widget.List, as: Choices

  def init(opts) do
    choices = Choices.init(items: ["Elixir", "Erlang", "Gleam"])
    %{choices: choices, picked: "nothing", size: Keyword.fetch!(opts, :dimensions)}
  end

  def event_to_msg(%Event.Text{text: text}, _state) when text in ["q", "Q"], do: {:msg, :quit}
  def event_to_msg(event, _state), do: {:msg, {:choices, event}}

  def update(:quit, state), do: {state, [Command.shutdown()]}

  def update({:choices, event}, state) do
    {choices, messages} = Choices.update(event, state.choices)
    picked = for {:selected, item} <- messages, reduce: state.picked, do: (_ -> item)
    %{state | choices: choices, picked: picked}
  end

  def view(%{choices: choices, picked: picked, size: {width, height}}) do
    Frame.from_rows(["Up/Down, Enter to pick, Q to quit", "Picked: #{picked}"], width, height)
    |> Frame.overlay(Choices.view(choices, {width - 2, 3}), 3, 4)
  end
end

TermUI.run(Picker)
```

The list appears under the help line with `> Elixir` highlighted. Press Down
and Enter, and the second line reads `Picked: Erlang`. `Frame.overlay/4` takes
a one-based column, then a row. TermUI ships text inputs, tables, trees, menus,
command palettes, dialogs, charts, and more; the
[Pure widgets guide](https://hexdocs.pm/term_ui/2.0.0-rc.2/widgets.html) lists
them, and [Widget recipes](https://hexdocs.pm/term_ui/2.0.0-rc.2/widget-recipes.html)
covers focus, forms, mouse, and selection.

### Load data without freezing the UI

`Command.async/2` runs a function in a separate process and maps its result to
a message. `Command.timer/2` delivers a message later. Here a one-second job
runs while a timer updates the screen every 250 ms. Save this as `report.exs`.

```elixir
defmodule Report do
  use TermUI.Elm

  alias TermUI.{Command, Event, Frame}

  def init(opts) do
    state = %{status: "Loading...", ticks: 0, size: Keyword.fetch!(opts, :dimensions)}
    load_total = fn -> Process.sleep(1_000); Enum.sum(1..100) end
    {state, [Command.async(load_total, &{:loaded, &1}), Command.timer(250, :tick)]}
  end

  def event_to_msg(%Event.Text{text: text}, _state) when text in ["q", "Q"], do: {:msg, :quit}
  def event_to_msg(_event, _state), do: :ignore

  def update(:tick, %{status: "Loading..."} = state),
    do: {%{state | ticks: state.ticks + 1}, [Command.timer(250, :tick)]}

  def update(:tick, state), do: state
  def update({:loaded, {:ok, total}}, state), do: %{state | status: "Total: #{total}"}
  def update({:loaded, {:error, reason}}, state), do: %{state | status: "Failed: #{inspect(reason)}"}
  def update(:quit, state), do: {state, [Command.shutdown()]}

  def view(%{status: status, ticks: ticks, size: {width, height}}) do
    Frame.from_rows([status, "Waited #{ticks * 250} ms", "Q: quit"], width, height)
  end
end

TermUI.run(Report)
```

The screen shows `Loading...` while `Waited` counts up, then `Total: 5050`. The
final wait is about 750 or 1000 ms, depending on timing. The runtime wraps the
function's return as `{:ok, value}`, or a raise, throw, or exit as
`{:error, reason}`, so a function that itself returns `{:ok, value}` reaches
the mapper as `{:ok, {:ok, value}}`. For a token stream, pair
`TermUI.Stream.ProducerAdapter` with `TermUI.Widget.Stream`; the adapter allows
one unacknowledged batch at a time and the widget counts dropped items. See
[`TermUI.Command`](https://hexdocs.pm/term_ui/2.0.0-rc.2/TermUI.Command.html).

### Show Markdown and a diff side by side

`TermUI.Layout` splits a rectangle into tracks, and `Layout.place/3` draws a
child frame into one. Widgets render without a runtime, so this script prints
the frame as text. Save it as `panes.exs`.

```elixir
alias TermUI.{Frame, Layout}
alias TermUI.Widget.{DiffViewer, MarkdownViewer}

notes = """
# Release notes

- Faster **startup**
- Fixed resize
"""

markdown = MarkdownViewer.init(content: notes)
diff = DiffViewer.init(before: "timeout: 5\nretries: 1", after: "timeout: 10\nretries: 1")

[left, right] = Layout.row(Layout.new({64, 5}), [Layout.fill(), Layout.fill()], gap: 2)

frame =
  Frame.new(64, 5)
  |> Layout.place(MarkdownViewer.view(markdown, Layout.dimensions(left)), left)
  |> Layout.place(DiffViewer.view(diff, Layout.dimensions(right)), right)

for row <- 1..frame.height, do: IO.puts(String.trim_trailing(Frame.row_text(frame, row)))
```

It prints:

```text
Release notes                    --- before
                                 +++ after
• Faster startup                    1      -timeout: 5
• Fixed resize                           1 +timeout: 10
                                    2    2  retries: 1
```

In a terminal, the heading, bold text, and diff lines are styled. Both viewers
scroll with the arrow keys; the Markdown viewer returns `{:copy, code}` for a
focused code block, and the diff viewer switches to a split view with S. Layout rectangles are
zero-based, like mouse coordinates.
[Markdown and diffs](https://hexdocs.pm/term_ui/2.0.0-rc.2/markdown-and-diffs.html)
covers streaming Markdown and syntax highlighting.

### Serve the application over SSH

`TermUI.Backend.SSH.Channel` runs one isolated runtime per SSH session inside
an OTP `:ssh` daemon. Your daemon owns host keys, authentication, and limits.
This script reuses `Counter` from `lib/counter.ex`. It creates a host key under
the system temp directory, listens on `127.0.0.1:2222` only, and accepts the
user `demo` with the password in `TERM_UI_SSH_PASSWORD`. It needs
`ssh-keygen`. Save it as `ssh.exs` and run
`TERM_UI_SSH_PASSWORD=choose-one mix run ssh.exs`.

```elixir
password = System.fetch_env!("TERM_UI_SSH_PASSWORD")
host_dir = Path.join(System.tmp_dir!(), "term_ui_ssh_host")
key = Path.join(host_dir, "ssh_host_ed25519_key")
File.mkdir_p!(host_dir)
unless File.exists?(key), do: {_, 0} = System.cmd("ssh-keygen", ["-q", "-t", "ed25519", "-N", "", "-f", key])

{:ok, _} = Application.ensure_all_started(:ssh)

{:ok, _daemon} =
  :ssh.daemon({127, 0, 0, 1}, 2222,
    system_dir: String.to_charlist(host_dir),
    user_passwords: [{~c"demo", String.to_charlist(password)}],
    ssh_cli: {TermUI.Backend.SSH.Channel, [Counter, [runtime_options: []]]}
  )

IO.puts("Listening on 127.0.0.1:2222. Connect with: ssh -p 2222 demo@127.0.0.1")
Process.sleep(:infinity)
```

From another terminal, run `ssh -p 2222 demo@127.0.0.1` and enter the
password. The counter appears in the SSH session at that terminal's size, and Q
ends only that session. Stop the daemon with Ctrl+C twice. The channel options
are a keyword list in a list, so keep the inner brackets. For an SSH server you
already run, `TermUI.Backend.SSH.start_session/2` drives a session directly. The
[Backend contract](https://hexdocs.pm/term_ui/2.0.0-rc.2/backend.html#ssh-sessions)
covers both, and the
[Browser backend](https://hexdocs.pm/term_ui/2.0.0-rc.2/web.html) guide serves
the same application over WebSockets.

## When to use something else

- Stay on [TermUI 1.0.0](https://hexdocs.pm/term_ui/1.0.0/) when your
  application uses the 1.x component processes (`TermUI.Component`) or the
  plural `TermUI.Widgets` modules and you need a stable release now. 2.0
  removes them.
- Use `IO.ANSI` from Elixir's standard library when a script only prints
  colored output once and reads no keys.
- If you depend on a global theme registry, a constraint layout solver, or
  development hot reload, read
  [Removed and deferred features](https://hexdocs.pm/term_ui/2.0.0-rc.2/removed-and-deferred.html)
  first: 2.0 does not include them.

## Documentation

Start here:

- [Getting started](https://hexdocs.pm/term_ui/2.0.0-rc.2/getting-started.html): run the example counter and follow one event through it.
- [Example lessons](https://hexdocs.pm/term_ui/2.0.0-rc.2/examples.html): four example applications, from a counter to browser and shell hosts.
- [Guide index](https://hexdocs.pm/term_ui/2.0.0-rc.2/guide-index.html): every guide, including maintainer and release notes.
- [`TermUI.Elm`](https://hexdocs.pm/term_ui/2.0.0-rc.2/TermUI.Elm.html): the application callbacks and return values.

Build an application:

- [Pure widgets](https://hexdocs.pm/term_ui/2.0.0-rc.2/widgets.html): every supplied widget and its messages.
- [Clipboard, selection, and mouse](https://hexdocs.pm/term_ui/2.0.0-rc.2/interaction.html): input normalization with `TermUI.Input`, mouse routing, and copy.
- [Testing](https://hexdocs.pm/term_ui/2.0.0-rc.2/testing.html): deterministic tests and physical terminal checks.

Choose a host:

- [Backend contract](https://hexdocs.pm/term_ui/2.0.0-rc.2/backend.html): local, SSH, and custom backends, and the NIF policy.
- [Browser backend](https://hexdocs.pm/term_ui/2.0.0-rc.2/web.html): the WebSocket protocol and shipped browser client.
- [Optional terminal sessions](https://hexdocs.pm/term_ui/2.0.0-rc.2/terminal-session.html): run a shell inside an application.

Move from 1.x:

- [Migration from 1.x to 2.0](https://hexdocs.pm/term_ui/2.0.0-rc.2/migration-2-0.html): public replacements for each 1.x API.
- [Widget migration parity](https://hexdocs.pm/term_ui/2.0.0-rc.2/widget-parity.html): the 2.0 replacement for each 1.x widget.

## Versions and support

- Current release: 2.0.0-rc.2, installed with `{:term_ui, "== 2.0.0-rc.2"}`.
  The stable release is 1.0.0. TermUI follows Semantic Versioning; release
  candidates may still change APIs before 2.0.0.
- Supported: Elixir 1.18.4 or later, below 2.0, on OTP 28 and 29. CI tests
  Elixir 1.18.4, 1.19, and 1.20 on OTP 28, and Elixir 1.20 on OTP 29.
- Maintenance: `main` gets 2.0 features and fixes. The 1.x line, on
  [`maint/1.x`](https://github.com/agentjido/term_ui/tree/maint/1.x), gets bug
  and security fixes until 2.0.0 ships, then security fixes only for 6 months.
- Report security issues through
  [GitHub private vulnerability reporting](https://github.com/agentjido/term_ui/security/advisories/new),
  as described in the
  [security policy](https://github.com/agentjido/term_ui/blob/main/SECURITY.md).
  Release notes are in the [changelog](https://hexdocs.pm/term_ui/2.0.0-rc.2/changelog.html).

## Community and contributing

- [Join the Jido Discord](https://jido.run/discord)
- [Report an issue](https://github.com/agentjido/term_ui/issues)
- [Contributing](https://github.com/agentjido/term_ui/blob/main/CONTRIBUTING.md)
- [Share examples and ask for help](https://hexdocs.pm/term_ui/2.0.0-rc.2/community.html)

## License

[MIT](https://github.com/agentjido/term_ui/blob/main/LICENSE)
