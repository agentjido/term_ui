# Runtime, data, backend and Mix task public API contracts, generated from the compiled modules.
# Review any diff here as a change to the public API.
defmodule TermUI.CoreAPITest do
  use Plumbline.APICase, async: true

  public_api Mix.Tasks.Termui.Run do
  end

  public_api TermUI do
    @function run: 1
    @function start_link: 1
    @spec run(module(), keyword()) :: :ok | {:error, term()}
    @spec start_link(module(), keyword()) :: GenServer.on_start()
  end

  public_api TermUI.App do
    @function run: 1
    @function start: 1
    @spec run(root_module(), keyword()) :: {:error, term()} | {:ok, :exited_normally}
    @spec shutdown(GenServer.server()) :: :ok
    @spec start(root_module(), keyword()) :: GenServer.on_start()
    @type root_module() :: module()
  end

  public_api TermUI.Backend do
    @callback abort_startup(state(), term()) :: :ok | {:error, term()}
    @callback capabilities(state()) :: map()
    @callback clipboard(state(), TermUI.Clipboard.Operation.t()) ::
                {:error, term()} | {:ok, state()}
    @callback draw(state(), TermUI.Frame.t()) :: {:error, term()} | {:ok, state()}
    @callback flush(state()) :: {:error, term()} | {:ok, state()}
    @callback init(keyword()) :: {:error, term()} | {:ok, state()}
    @callback invalidate(state()) :: {:error, term()} | {:ok, state()}
    @callback poll_event(state(), non_neg_integer()) ::
                {:error, term(), state()} | {:ok, event(), state()} | {:timeout, state()}
    @callback resize(state(), size()) :: {:error, term()} | {:ok, state()}
    @callback resume(state()) :: {:error, term()} | {:ok, state()}
    @callback shutdown(state(), term()) :: :ok | {:error, term()}
    @callback size(state()) :: {:error, term()} | {:ok, size()}
    @optional_callbacks abort_startup: 2
    @optional_callbacks clipboard: 2
    @optional_callbacks invalidate: 1
    @optional_callbacks resume: 1
    @type cell() :: {String.t(), color(), color(), [atom()]}
    @type color() :: 0..255 | :default | atom() | {0..255, 0..255, 0..255}
    @type event() :: TermUI.Event.t()
    @type position() :: {row :: pos_integer(), column :: pos_integer()}
    @type size() :: {rows :: pos_integer(), columns :: pos_integer()}
    @type spec() :: :auto | :raw | :tty | module() | {module(), keyword()}
    @type state() :: term()
  end

  public_api TermUI.Backend.SSH do
    @function disconnect: 1
    @function start_session: 1
    @function stop_session: 1
    @spec ack_output(GenServer.server(), reference(), :ok | {:error, term()}) :: :ok
    @spec disconnect(GenServer.server(), term()) :: :ok
    @spec input(GenServer.server(), iodata()) :: :ok | {:error, term()}
    @spec resize(GenServer.server(), pos_integer(), pos_integer()) :: :ok | {:error, term()}
    @spec send_event(GenServer.server(), TermUI.Event.t()) :: :ok | {:error, term()}
    @spec session_info(GenServer.server()) :: map()
    @spec start_session(module(), keyword()) :: GenServer.on_start()
    @spec stop_session(GenServer.server(), term()) :: :ok
    @struct capabilities: :required, session: :required, size: :required
    @type mouse_mode() :: :all | :click | :drag | :none
    @type t() :: %TermUI.Backend.SSH{
            capabilities: map(),
            session: pid(),
            size: TermUI.Backend.size()
          }
  end

  public_api TermUI.Backend.SSH.Channel do
  end

  public_api TermUI.Cell do
    @function new: 1
    @spec add_attr(t(), attribute()) :: t()
    @spec empty() :: t()
    @spec empty?(t()) :: boolean()
    @spec equal?(t(), t()) :: boolean()
    @spec has_attr?(t(), attribute()) :: boolean()
    @spec named_colors() :: [atom(), ...]
    @spec new(String.t(), keyword()) :: t()
    @spec put_bg(t(), color()) :: t()
    @spec put_char(t(), String.t()) :: t()
    @spec put_fg(t(), color()) :: t()
    @spec remove_attr(t(), attribute()) :: t()
    @spec schema() :: Zoi.schema()
    @spec valid_attributes() :: [attribute(), ...]
    @spec wide?(t()) :: boolean()
    @spec wide_placeholder(t()) :: t()
    @spec wide_placeholder?(t()) :: boolean()
    @spec width(t()) :: non_neg_integer()
    @struct attrs: :optional,
            bg: :optional,
            char: :optional,
            fg: :optional,
            wide_placeholder: :optional,
            width: :optional
    @type attribute() ::
            :blink | :bold | :dim | :hidden | :italic | :reverse | :strikethrough | :underline
    @type color() :: 0..255 | TermUI.Style.named_color() | {0..255, 0..255, 0..255}
    @type t() :: %TermUI.Cell{
            attrs: MapSet.t(attribute()),
            bg: color(),
            char: String.t(),
            fg: color(),
            wide_placeholder: boolean(),
            width: 0 | 1 | 2
          }
  end

  public_api TermUI.CharacterSet do
    @spec box_bottom(non_neg_integer()) :: String.t()
    @spec box_top(non_neg_integer()) :: String.t()
    @spec current() :: charset()
    @spec current_charset() :: t()
    @spec get(charset()) :: t()
    @spec horizontal_line(non_neg_integer()) :: String.t()
    @spec keys() :: [atom(), ...]
    @spec vertical_line(non_neg_integer()) :: [String.t()]
    @type charset() :: :ascii | :unicode
    @type t() :: %{
            tl: String.t(),
            tr: String.t(),
            bl: String.t(),
            br: String.t(),
            tl_round: String.t(),
            tr_round: String.t(),
            bl_round: String.t(),
            br_round: String.t(),
            h_line: String.t(),
            v_line: String.t(),
            h_line_heavy: String.t(),
            v_line_heavy: String.t(),
            t_up: String.t(),
            t_down: String.t(),
            t_left: String.t(),
            t_right: String.t(),
            cross: String.t(),
            bar_full: String.t(),
            bar_empty: String.t(),
            bar_levels: [String.t()],
            sparkline_levels: [String.t()],
            check: String.t(),
            cross_mark: String.t(),
            arrow_up: String.t(),
            arrow_down: String.t(),
            arrow_left: String.t(),
            arrow_right: String.t(),
            arrow_up_down: String.t(),
            triangle_up: String.t(),
            triangle_down: String.t(),
            triangle_left: String.t(),
            triangle_right: String.t(),
            bullet: String.t(),
            bullet_empty: String.t(),
            pointer: String.t(),
            info: String.t(),
            warning: String.t(),
            loading: String.t(),
            spinner_frames: [String.t()],
            ellipsis: String.t(),
            dot: String.t()
          }
  end

  public_api TermUI.Clipboard do
    @function clear: 0
    @function clear_operation: 0
    @function copy: 1
    @function operation: 1
    @spec clear(keyword()) :: TermUI.Command.clipboard_command()
    @spec clear_operation(keyword()) :: TermUI.Clipboard.Operation.t()
    @spec copy(term(), keyword()) :: TermUI.Command.clipboard_command()
    @spec operation(term(), keyword()) :: TermUI.Clipboard.Operation.t()
    @spec osc52_supported?() :: boolean()
    @spec sequence(TermUI.Clipboard.Operation.t()) :: {:error, term()} | {:ok, String.t()}
  end

  public_api TermUI.Clipboard.Operation do
    @spec schema() :: Zoi.schema()
    @struct content: :optional, kind: :required, max_bytes: :optional, target: :optional
    @type t() :: %TermUI.Clipboard.Operation{
            content: String.t(),
            kind: :clear | :write,
            max_bytes: pos_integer(),
            target: target()
          }
    @type target() :: :clipboard | :primary | :secondary
  end

  public_api TermUI.Color.Converter do
    @spec grayscale?({0..255, 0..255, 0..255}) :: boolean()
    @spec luminance_weights() :: {float(), float(), float()}
    @spec rgb_to_16({0..255, 0..255, 0..255}, :bg | :fg) :: 100..107 | 30..37 | 40..47 | 90..97
    @spec rgb_to_256({0..255, 0..255, 0..255}) :: 0..255
  end

  public_api TermUI.Command do
    @function async: 1
    @function clipboard: 1
    @function shutdown: 0
    @spec async((-> term()), (async_result() -> term())) :: async_command()
    @spec clipboard(TermUI.Clipboard.Operation.t(), (term() -> term())) :: clipboard_command()
    @spec message(term()) :: message_command()
    @spec quit() :: shutdown_command()
    @spec quit(term()) :: shutdown_command()
    @spec schema() :: Zoi.schema()
    @spec send(pid(), term()) :: send_command()
    @spec shutdown(term()) :: shutdown_command()
    @spec timer(non_neg_integer(), term()) :: timer_command()
    @spec valid?(term()) :: boolean()
    @struct kind: :required, value: :required
    @type async_command() :: %TermUI.Command{
            kind: :async,
            value: {(-> term()), (async_result() -> term())}
          }
    @type async_result() :: {:error, term()} | {:ok, term()}
    @type clipboard_command() :: %TermUI.Command{
            kind: :clipboard,
            value: {TermUI.Clipboard.Operation.t(), (term() -> term())}
          }
    @type kind() :: :async | :clipboard | :message | :send | :shutdown | :timer
    @type message_command() :: %TermUI.Command{kind: :message, value: term()}
    @type send_command() :: %TermUI.Command{kind: :send, value: {pid(), term()}}
    @type shutdown_command() :: %TermUI.Command{kind: :shutdown, value: term()}
    @type t() ::
            async_command()
            | clipboard_command()
            | message_command()
            | send_command()
            | shutdown_command()
            | timer_command()
    @type timer_command() :: %TermUI.Command{kind: :timer, value: {non_neg_integer(), term()}}
  end

  public_api TermUI.Config do
    @spec merge_runtime_options(keyword()) :: {:error, error()} | {:ok, keyword()}
    @type error() :: {:invalid_legacy_config, atom(), term(), String.t()}
  end

  public_api TermUI.DisplayWidth do
    @function pad: 2
    @spec double_width?(String.t()) :: boolean()
    @spec pad(String.t(), non_neg_integer(), keyword()) :: String.t()
    @spec string_width(String.t()) :: non_neg_integer()
    @spec truncate(String.t(), non_neg_integer()) :: {String.t(), non_neg_integer()}
    @spec width(String.t()) :: non_neg_integer()
    @spec zero_width?(String.t()) :: boolean()
  end

  public_api TermUI.Elm do
    @callback event_to_msg(TermUI.Event.t(), state()) :: :ignore | {:msg, message()}
    @callback handle_info(term(), state()) :: update_result()
    @callback init(keyword()) :: state() | {state(), [TermUI.Command.t()]}
    @callback terminate(term(), state()) :: term()
    @callback update(message(), state()) :: update_result()
    @callback view(state()) :: TermUI.Frame.t()
    @optional_callbacks handle_info: 2
    @optional_callbacks init: 1
    @optional_callbacks terminate: 2
    @type message() :: term()
    @type state() :: term()
    @type update_result() :: :noreply | state() | {state(), [TermUI.Command.t()]}
  end

  public_api TermUI.Event do
    @function focus: 1
    @function key: 1
    @function mouse: 4
    @function paste: 1
    @function resize: 2
    @function text: 1
    @spec focus(:gained | :lost, keyword()) :: TermUI.Event.Focus.t()
    @spec has_modifier?(TermUI.Event.Key.t() | TermUI.Event.Mouse.t(), atom()) :: boolean()
    @spec key(String.t() | atom(), keyword()) :: TermUI.Event.Key.t()
    @spec mouse(
            TermUI.Event.Mouse.action(),
            TermUI.Event.Mouse.button(),
            non_neg_integer(),
            non_neg_integer(),
            keyword()
          ) :: TermUI.Event.Mouse.t()
    @spec paste(String.t(), keyword()) :: TermUI.Event.Paste.t()
    @spec resize(pos_integer(), pos_integer(), keyword()) :: TermUI.Event.Resize.t()
    @spec schema() :: Zoi.schema()
    @spec text(String.t(), keyword()) :: TermUI.Event.Text.t()
    @spec type(t()) :: :focus | :key | :mouse | :paste | :resize | :text
    @type t() ::
            TermUI.Event.Focus.t()
            | TermUI.Event.Key.t()
            | TermUI.Event.Mouse.t()
            | TermUI.Event.Paste.t()
            | TermUI.Event.Resize.t()
            | TermUI.Event.Text.t()
  end

  public_api TermUI.Event.Focus do
    @struct action: :required, timestamp: :optional
    @type t() :: %TermUI.Event.Focus{action: :gained | :lost, timestamp: integer()}
  end

  public_api TermUI.Event.Key do
    @struct key: :required, modifiers: :optional, timestamp: :optional
    @type t() :: %TermUI.Event.Key{
            key: String.t() | atom(),
            modifiers: [atom()],
            timestamp: integer()
          }
  end

  public_api TermUI.Event.Mouse do
    @struct action: :required,
            button: :required,
            modifiers: :optional,
            timestamp: :optional,
            x: :required,
            y: :required
    @type action() :: :drag | :move | :press | :release | :scroll_down | :scroll_up
    @type button() :: :left | :middle | :right | nil
    @type t() :: %TermUI.Event.Mouse{
            action: action(),
            button: button(),
            modifiers: [atom()],
            timestamp: integer(),
            x: non_neg_integer(),
            y: non_neg_integer()
          }
  end

  public_api TermUI.Event.Paste do
    @struct content: :required, timestamp: :optional
    @type t() :: %TermUI.Event.Paste{content: String.t(), timestamp: integer()}
  end

  public_api TermUI.Event.Resize do
    @struct height: :required, timestamp: :optional, width: :required
    @type t() :: %TermUI.Event.Resize{
            height: pos_integer(),
            timestamp: integer(),
            width: pos_integer()
          }
  end

  public_api TermUI.Event.Text do
    @struct text: :required, timestamp: :optional
    @type t() :: %TermUI.Event.Text{text: String.t(), timestamp: integer()}
  end

  public_api TermUI.Focus do
    @function new: 0
    @function new: 1
    @spec disable(t(), term()) :: t()
    @spec enable(t(), term()) :: t()
    @spec focus(t(), term()) :: t()
    @spec focused?(t(), term()) :: boolean()
    @spec new(Enumerable.t(), keyword()) :: t()
    @spec next(t()) :: t()
    @spec previous(t()) :: t()
    @spec route(TermUI.Event.t(), t()) :: {t(), [term()]}
    @struct active: :optional,
            current: :optional,
            disabled: :optional,
            order: :optional,
            wrap: :optional
    @type t() :: %TermUI.Focus{
            active: boolean(),
            current: nil | term(),
            disabled: [term()],
            order: [term()],
            wrap: boolean()
          }
  end

  public_api TermUI.Frame do
    @function from_rows: 3
    @function new: 2
    @spec cell(t(), pos_integer(), pos_integer()) :: TermUI.Cell.t()
    @spec cells(t()) :: [{position(), TermUI.Backend.cell()}]
    @spec diff(nil | t(), t()) :: [{position(), TermUI.Backend.cell()}]
    @spec fit(iodata(), non_neg_integer()) :: String.t()
    @spec from_rows([row()], pos_integer(), pos_integer(), keyword()) :: t()
    @spec new(pos_integer(), pos_integer(), keyword()) :: t()
    @spec overlay(t(), t(), pos_integer(), pos_integer()) :: t()
    @spec put_cell(t(), pos_integer(), pos_integer(), TermUI.Cell.t()) :: t()
    @spec put_row(t(), pos_integer(), row()) :: t()
    @spec put_rows(t(), pos_integer(), [row()]) :: t()
    @spec row_text(t(), pos_integer()) :: String.t()
    @spec schema() :: Zoi.schema()
    @spec wrap(String.t(), pos_integer()) :: [String.t()]
    @struct cells: :optional, cursor: :optional, height: :required, width: :required
    @type cursor() :: nil | {pos_integer(), pos_integer()}
    @type position() :: {row :: pos_integer(), column :: pos_integer()}
    @type row() :: [span()] | iodata()
    @type span() :: String.t() | {iodata(), TermUI.Style.t()}
    @type t() :: %TermUI.Frame{
            cells: %{optional(position()) => TermUI.Cell.t()},
            cursor: cursor(),
            height: pos_integer(),
            width: pos_integer()
          }
  end

  public_api TermUI.Input do
    @function composition: 1
    @function paste: 1
    @function special_key: 1
    @function text: 1
    @spec composition(String.t(), [option()]) :: TermUI.Event.Text.t()
    @spec paste(String.t(), [option()]) :: TermUI.Event.Paste.t()
    @spec special_key(String.t() | atom(), [option()]) :: TermUI.Event.Key.t()
    @spec text(String.t(), [option()]) :: TermUI.Event.Text.t()
    @type option() :: {:modifiers, [atom()]} | {:timestamp, integer()}
  end

  public_api TermUI.Layout do
    @function bounded: 1
    @function column: 2
    @function content: 1
    @function grid: 2
    @function region: 2
    @function row: 2
    @spec at(
            rect(),
            {non_neg_integer(), non_neg_integer()},
            {non_neg_integer(), non_neg_integer()}
          ) ::
            rect()
    @spec bounded(base_track(), keyword()) ::
            {:bounded, base_track(), non_neg_integer(), maximum()}
    @spec column(rect(), [track()], keyword()) :: [rect()]
    @spec content(non_neg_integer(), keyword()) ::
            {:bounded, non_neg_integer(), non_neg_integer(), maximum()}
    @spec dimensions(rect()) :: {non_neg_integer(), non_neg_integer()}
    @spec fill() :: :fill
    @spec fixed(non_neg_integer()) :: non_neg_integer()
    @spec grid(rect(), non_neg_integer(), keyword()) :: [rect()]
    @spec inset(rect(), padding()) :: rect()
    @spec new({non_neg_integer(), non_neg_integer()}) ::
            {0, 0, non_neg_integer(), non_neg_integer()}
    @spec percentage(number()) :: {:percentage, number()}
    @spec place(TermUI.Frame.t(), TermUI.Frame.t(), rect()) :: TermUI.Frame.t()
    @spec ratio(float() | pos_integer()) :: {:weight, float() | pos_integer()}
    @spec region(term(), rect(), keyword()) :: TermUI.Mouse.Region.t() | nil
    @spec row(rect(), [track()], keyword()) :: [rect()]
    @type base_track() ::
            :fill
            | non_neg_integer()
            | {:percentage, number()}
            | {:weight, float() | pos_integer()}
    @type maximum() :: :infinity | non_neg_integer()
    @type padding() ::
            non_neg_integer()
            | {non_neg_integer(), non_neg_integer(), non_neg_integer(), non_neg_integer()}
    @type rect() ::
            {x :: non_neg_integer(), y :: non_neg_integer(), width :: non_neg_integer(),
             height :: non_neg_integer()}
    @type track() :: base_track() | {:bounded, base_track(), non_neg_integer(), maximum()}
  end

  public_api TermUI.Markdown do
    @function render: 2
    @function render_with_elements: 2
    @spec available?() :: true
    @spec code_blocks(String.t() | TermUI.Markdown.Document.t()) :: [element()]
    @spec parse(String.t()) :: {:error, term()} | {:ok, MDEx.Document.t()}
    @spec render(String.t() | TermUI.Markdown.Document.t(), pos_integer(), keyword()) :: [
            styled_line()
          ]
    @spec render_with_elements(
            String.t() | TermUI.Markdown.Document.t(),
            pos_integer(),
            keyword()
          ) ::
            result()
    @type element() :: %{
            id: String.t(),
            type: :code_block,
            content: String.t(),
            language: String.t() | nil,
            start_line: non_neg_integer(),
            end_line: non_neg_integer()
          }
    @type result() :: %{
            lines: [styled_line()],
            elements: [element()],
            content_height: non_neg_integer()
          }
    @type styled_line() :: [TermUI.Frame.span()]
  end

  public_api TermUI.Markdown.Document do
    @function new: 0
    @function new: 1
    @spec append(t(), String.t()) :: t()
    @spec committed_bytes(t()) :: non_neg_integer()
    @spec new(String.t(), keyword()) :: t()
    @spec replace(t(), String.t()) :: t()
    @struct content: :optional,
            content_limit: :optional,
            parsed_segments: :optional,
            pending: :optional,
            segments: :optional
    @type segment() :: %{source: String.t(), nodes: [struct()]}
    @type t() :: %TermUI.Markdown.Document{
            content: String.t(),
            content_limit: pos_integer(),
            parsed_segments: non_neg_integer(),
            pending: String.t(),
            segments: [segment()]
          }
  end

  public_api TermUI.Mouse do
    @function region: 5
    @spec clip(TermUI.Mouse.Region.t(), integer(), integer()) :: {integer(), integer()}
    @spec contains?(TermUI.Mouse.Region.t(), integer(), integer()) :: boolean()
    @spec hit_test([TermUI.Mouse.Region.t()], integer(), integer()) ::
            :none | {:ok, TermUI.Mouse.Region.t(), {integer(), integer()}}
    @spec overlap?(TermUI.Mouse.Region.t(), TermUI.Mouse.Region.t()) :: boolean()
    @spec region(
            term(),
            non_neg_integer(),
            non_neg_integer(),
            pos_integer(),
            pos_integer(),
            keyword()
          ) :: TermUI.Mouse.Region.t()
    @spec route([TermUI.Mouse.Region.t()], TermUI.Event.Mouse.t()) ::
            :none | {:ok, term(), TermUI.Event.Mouse.t()}
    @spec route_all([TermUI.Mouse.Region.t()], TermUI.Event.Mouse.t()) :: [
            {term(), TermUI.Event.Mouse.t()}
          ]
    @spec to_global(TermUI.Mouse.Region.t(), integer(), integer()) :: {integer(), integer()}
    @spec to_local(TermUI.Mouse.Region.t(), integer(), integer()) :: {integer(), integer()}
  end

  public_api TermUI.Mouse.Region do
    @spec schema() :: Zoi.schema()
    @struct height: :required,
            id: :required,
            metadata: :optional,
            width: :required,
            x: :required,
            y: :required,
            z_index: :optional
    @type t() :: %TermUI.Mouse.Region{
            height: pos_integer(),
            id: term(),
            metadata: map(),
            width: pos_integer(),
            x: non_neg_integer(),
            y: non_neg_integer(),
            z_index: integer()
          }
  end

  public_api TermUI.Mouse.Tracker do
    @function new: 0
    @spec dragging?(t()) :: boolean()
    @spec hover(t(), term()) :: {t(), [term()]}
    @spec hovered(t()) :: term()
    @spec new(keyword()) :: t()
    @spec reset_drag(t()) :: t()
    @spec update(t(), TermUI.Event.Mouse.t()) :: {t(), [term()]}
    @struct button_down: :optional,
            drag_threshold: :optional,
            dragging: :optional,
            hovered: :optional,
            last_position: :optional,
            press_position: :optional
    @type t() :: %TermUI.Mouse.Tracker{
            button_down: TermUI.Event.Mouse.button(),
            drag_threshold: non_neg_integer(),
            dragging: boolean(),
            hovered: term(),
            last_position: nil | {integer(), integer()},
            press_position: nil | {integer(), integer()}
          }
  end

  public_api TermUI.Runtime do
    @function shutdown: 1
    @function sync: 1
    @spec capabilities(GenServer.server()) :: map()
    @spec force_render(GenServer.server()) :: :ok
    @spec get_state(GenServer.server()) :: state()
    @spec info(GenServer.server()) :: info()
    @spec run([option()]) :: :ok | {:error, term()}
    @spec send_message(GenServer.server(), :root | term(), term()) ::
            :ok | {:error, {:component_routing_removed, term(), String.t()}}
    @spec send_message(GenServer.server(), term()) :: :ok
    @spec shutdown(GenServer.server(), term()) :: :ok
    @spec start_link([option()]) :: GenServer.on_start()
    @spec sync(GenServer.server(), timeout()) :: :ok
    @type info() :: %{
            app_state: term(),
            dimensions: {pos_integer(), pos_integer()},
            capabilities: map(),
            status: :final_render_pending | :running | :stopping,
            frames_rendered: non_neg_integer()
          }
    @type option() ::
            {:backend, TermUI.Backend.spec()}
            | {:backend_opts, keyword()}
            | {:name, GenServer.name()}
            | {:render_interval, pos_integer()}
            | {:root, module()}
            | {:suppress_logger, boolean()}
    @type state() :: %{
            app: module(),
            app_state: term(),
            backend: module(),
            backend_manager: pid(),
            logger_token: nil | {reference(), pid()},
            capabilities: map(),
            dimensions: {pos_integer(), pos_integer()},
            render_interval: pos_integer(),
            render_timer: nil | {reference(), reference()},
            dirty: boolean(),
            status: :final_render_pending | :running | :stopping,
            stop_reason: term(),
            async_tasks: map(),
            async_monitors: map(),
            async_links: MapSet.t(pid()),
            frames_rendered: non_neg_integer(),
            run_result: nil | {pid(), reference()}
          }
  end

  public_api TermUI.Selection do
    @spec active?(t()) :: boolean()
    @spec anchor(t()) :: nil | position()
    @spec clear(t()) :: t()
    @spec contains?(t(), position()) :: boolean()
    @spec empty?(t()) :: boolean()
    @spec extend(t(), position()) :: t()
    @spec extract(t(), String.t()) :: String.t()
    @spec head(t()) :: nil | position()
    @spec length(t()) :: non_neg_integer()
    # Mirrors the `%__MODULE__{}` spec in lib/term_ui/selection.ex.
    # credo:disable-for-next-line Credo.Check.Warning.SpecWithStruct
    @spec new() :: %TermUI.Selection{anchor: nil, head: nil}
    @spec range(t()) :: nil | {position(), position()}
    @spec replace(t(), String.t(), String.t()) :: {String.t(), position(), t()}
    @spec schema() :: Zoi.schema()
    @spec select_all(t(), String.t()) :: t()
    @spec select_line(t(), String.t(), position()) :: t()
    @spec select_word(t(), String.t(), position()) :: t()
    @spec start(t(), position()) :: t()
    @struct anchor: :optional, head: :optional
    @type position() :: non_neg_integer()
    @type t() :: %TermUI.Selection{anchor: nil | position(), head: nil | position()}
  end

  public_api TermUI.Shortcut do
    @function key: 1
    @function new: 0
    @function new: 1
    @spec disable(t()) :: t()
    @spec enable(t()) :: t()
    @spec key(String.t() | atom(), [atom()]) :: stroke()
    @spec new(Enumerable.t(), keyword()) :: t()
    @spec reset(t()) :: t()
    @spec route(TermUI.Event.t(), t()) :: {t(), [term()]}
    @struct bindings: :optional,
            enabled: :optional,
            last_timestamp: :optional,
            pending: :optional,
            timeout_ms: :optional
    @type binding() :: %{sequence: [stroke()], message: term()}
    @type stroke() :: %{key: String.t() | atom(), modifiers: [atom()]}
    @type t() :: %TermUI.Shortcut{
            bindings: [binding()],
            enabled: boolean(),
            last_timestamp: integer() | nil,
            pending: [stroke()],
            timeout_ms: pos_integer()
          }
  end

  public_api TermUI.Snapshot do
    @spec new([term()], [error()]) :: t(term())
    @struct errors: :required, items: :required, status: :required
    @type error() :: %{source: term(), reason: term()}
    @type status() :: :error | :ok | :partial
    @type t(item) :: %TermUI.Snapshot{errors: [error()], items: [item], status: status()}
  end

  public_api TermUI.Snapshot.ClusterProvider do
    @function collect: 1
    @spec collect([term()], keyword()) :: TermUI.Snapshot.t(item())
    @spec local_snapshot() :: %{
            node: atom(),
            status: :up,
            processes: non_neg_integer(),
            memory: non_neg_integer(),
            uptime: non_neg_integer()
          }
    @type item() :: %{
            node: term(),
            status: :down | :partial | :up,
            processes: non_neg_integer(),
            memory: non_neg_integer(),
            uptime: nil | non_neg_integer()
          }
  end

  public_api TermUI.Snapshot.ProcessProvider do
    @function collect: 1
    @function local: 0
    @spec collect([term()], keyword()) :: TermUI.Snapshot.t(item())
    @spec local(keyword()) :: TermUI.Snapshot.t(item())
    @type item() :: %{
            pid: term(),
            name: nil | term(),
            memory: non_neg_integer(),
            reductions: non_neg_integer(),
            message_queue_len: non_neg_integer()
          }
  end

  public_api TermUI.Snapshot.SupervisionTreeProvider do
    @function collect: 1
    @spec collect(term(), keyword()) :: TermUI.Snapshot.t(TermUI.Widget.TreeView.tree_node())
  end

  public_api TermUI.Stream.ProducerAdapter do
    @function child_spec: 1
    @function push: 2
    @function push_many: 2
    @spec ack(t(), reference()) :: :ok | {:error, :unknown_batch}
    @spec monitor_producer(t(), pid()) :: :ok
    @spec pause(t()) :: :ok
    @spec push(t(), term(), timeout()) :: :ok | {:error, :buffer_full}
    @spec push_many(t(), Enumerable.t(), timeout()) :: :ok | {:error, :buffer_full}
    @spec resume(t()) :: :ok
    @spec start_link(keyword()) :: GenServer.on_start()
    @spec stats(t()) :: map()
    @spec stop(t()) :: :ok
    @struct batch_size: :optional,
            buffer: :optional,
            consumer: :required,
            consumer_monitor: :required,
            dropped_count: :optional,
            in_flight: :optional,
            in_flight_count: :optional,
            limit: :optional,
            overflow: :optional,
            paused: :optional,
            producers: :optional,
            received_count: :optional,
            rejected_count: :optional,
            tag: :optional
    @type overflow() :: :drop_newest | :drop_oldest | :reject
    @type t() :: atom() | pid() | {:global, term()} | {:via, module(), term()}
  end

  public_api TermUI.Style do
    @spec add_attr(t(), attr()) :: t()
    @spec bg(t(), color() | nil) :: t()
    @spec blink(t()) :: t()
    @spec bold(t()) :: t()
    @spec build_variants(map()) :: map()
    @spec clear_attrs(t()) :: t()
    @spec convert_for_terminal(color(), :color_16 | :color_256 | :true_color) :: color()
    @spec create_variant(t(), t()) :: t()
    @spec dim(t()) :: t()
    @spec empty?(t()) :: boolean()
    @spec equal?(t(), t()) :: boolean()
    @spec fg(t(), color() | nil) :: t()
    @spec from(keyword() | map()) :: t()
    @spec get_variant(map(), atom()) :: t()
    @spec has_attr?(t(), attr()) :: boolean()
    @spec hidden(t()) :: t()
    @spec inherit(t(), t()) :: t()
    @spec italic(t()) :: t()
    @spec merge(t(), t()) :: t()
    @spec new() :: t()
    @spec new(keyword() | map()) :: t()
    @spec remove_attr(t(), attr()) :: t()
    @spec reset(t()) :: t()
    @spec reverse(t()) :: t()
    @spec rgb_to_indexed({integer(), integer(), integer()}) :: integer()
    @spec schema() :: Zoi.schema()
    @spec semantic(atom()) :: named_color()
    @spec strikethrough(t()) :: t()
    @spec to_cell(t(), String.t()) :: TermUI.Cell.t()
    @spec to_named(color()) :: named_color()
    @spec to_rgb(color()) :: {integer(), integer(), integer()}
    @spec underline(t()) :: t()
    @struct attrs: :optional, bg: :optional, fg: :optional
    @type attr() ::
            :blink | :bold | :dim | :hidden | :italic | :reverse | :strikethrough | :underline
    @type color() :: indexed_color() | named_color() | rgb_color()
    @type indexed_color() :: {:indexed, 0..255}
    @type named_color() ::
            :black
            | :blue
            | :bright_black
            | :bright_blue
            | :bright_cyan
            | :bright_green
            | :bright_magenta
            | :bright_red
            | :bright_white
            | :bright_yellow
            | :cyan
            | :default
            | :green
            | :magenta
            | :red
            | :white
            | :yellow
    @type rgb_color() :: {:rgb, 0..255, 0..255, 0..255}
    @type t() :: %TermUI.Style{attrs: MapSet.t(attr()), bg: color() | nil, fg: color() | nil}
  end

  public_api TermUI.SyntaxHighlighter do
    @callback highlight(source :: String.t(), language :: String.t() | nil) :: result()
    @function lines: 2
    @function spans: 2
    @spec default_max_bytes() :: 100_000
    @spec lines(String.t(), String.t() | nil, keyword()) :: [[TermUI.Frame.span()]]
    @spec spans(String.t(), String.t() | nil, keyword()) :: [TermUI.Frame.span()]
    @spec style(token_type()) :: TermUI.Style.t()
    @type result() :: :skip | {:error, term()} | {:ok, [token()]}
    @type token() :: {token_type(), iodata()}
    @type token_type() :: atom() | {atom(), atom()}
  end

  public_api TermUI.SyntaxHighlighter.Makeup do
  end

  public_api TermUI.TermUtils do
    @function safe_command: 2
    @function safe_infocmp: 1
    @function safe_stty: 1
    @function safe_test: 1
    @spec safe_command(binary(), [binary()], options()) :: result()
    @spec safe_infocmp([binary()], options()) :: result()
    @spec safe_stty([binary()], options()) :: result()
    @spec safe_test([binary()], options()) :: result()
    @spec validate_stty_settings(binary()) :: :ok | {:error, :invalid_stty_settings}
    @spec validate_stty_size(binary()) :: :ok | {:error, :invalid_size_format}
    @type options() :: [timeout: pos_integer(), validate: (binary() -> :error | :ok)]
    @type reason() ::
            :command_not_found
            | :execution_failed
            | :invalid_arguments
            | :not_tty
            | :output_validation_failed
            | :timeout
            | term()
    @type result() :: {:error, reason()} | {:ok, binary()}
  end

  public_api TermUI.TerminalSession do
    @function start: 0
    @spec acknowledge(pid(), pos_integer()) :: :ok | {:error, term()}
    @spec info(pid()) :: map()
    @spec input(pid(), TermUI.Event.t()) :: :ok | {:error, term()}
    @spec start(keyword()) :: GenServer.on_start()
    @spec stop(pid()) :: :ok
  end

  public_api TermUI.TerminalSession.Frame do
    @spec from_snapshot(map(), TermUI.Backend.size()) :: TermUI.Frame.t()
  end

  public_api TermUI.Test.DeterministicBackend do
    @spec resize(pid(), pos_integer(), pos_integer()) :: :ok
    @spec send_event(pid(), TermUI.Event.t()) :: :ok
    @type snapshot() :: %{
            size: TermUI.Backend.size(),
            capabilities: map(),
            frames: [TermUI.Frame.t()],
            pending_events: [TermUI.Event.t()],
            queued_events_delivered: non_neg_integer(),
            clipboard_operations: [TermUI.Clipboard.Operation.t()],
            flushes: non_neg_integer(),
            shutdown_reason: term()
          }
    @type state() :: %{
            owner: pid(),
            size: TermUI.Backend.size(),
            capabilities: map(),
            events: [TermUI.Event.t()],
            queued_events_delivered: non_neg_integer(),
            frames: [TermUI.Frame.t()],
            clipboard_operations: [TermUI.Clipboard.Operation.t()],
            flushes: non_neg_integer(),
            fail: atom() | nil
          }
  end

  public_api TermUI.Theme do
    @function new: 0
    @function style: 2
    @function style: 3
    @function value: 2
    @spec default() :: t()
    @spec for_capabilities(t(), map()) :: t()
    @spec merge(t(), t()) :: t()
    @spec new(keyword()) :: t()
    @spec put_style(t(), term(), style_entry()) :: t()
    @spec put_value(t(), term(), term()) :: t()
    @spec style(t(), term(), atom(), TermUI.Style.t() | nil) :: TermUI.Style.t()
    @spec value(t(), term(), term()) :: term()
    @struct name: :optional, styles: :optional, values: :optional
    @type style_entry() :: %{optional(atom()) => TermUI.Style.t()} | TermUI.Style.t()
    @type t() :: %TermUI.Theme{
            name: term(),
            styles: %{optional(term()) => style_entry()},
            values: map()
          }
  end

  public_api TermUI.WebBackend do
    @function disconnect: 1
    @function start_session: 1
    @spec disconnect(GenServer.server(), term()) :: :ok
    @spec input(GenServer.server(), term()) :: :ok | {:error, term()}
    @spec session_info(GenServer.server()) :: map()
    @spec start_session(module(), keyword()) :: GenServer.on_start()
    @spec stop_session(GenServer.server()) :: :ok
    @struct capabilities: :required, session: :required, size: :required
    @type t() :: %TermUI.WebBackend{
            capabilities: map(),
            session: pid(),
            size: TermUI.Backend.size()
          }
  end

  public_api TermUI.WebBackend.Protocol do
    @spec default_limits() :: %{width: 300, height: 120, text_bytes: 4096, paste_bytes: 65_536}
    @spec event(term(), TermUI.Backend.size(), limits()) ::
            {:error, :invalid_input | :unsupported_version} | {:ok, TermUI.Event.t()}
    @spec frame(TermUI.Frame.t() | nil, TermUI.Frame.t(), pos_integer(), nil | pos_integer()) ::
            map()
    @spec limits(map()) :: {:error, :invalid_limits} | {:ok, limits()}
    @spec size(term(), limits()) :: {:error, :invalid_size} | {:ok, TermUI.Backend.size()}
    @spec version() :: 1
    @type limits() :: %{
            width: pos_integer(),
            height: pos_integer(),
            text_bytes: pos_integer(),
            paste_bytes: pos_integer()
          }
  end
end
