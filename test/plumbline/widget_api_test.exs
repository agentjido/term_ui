# Widget public API contracts, generated from the compiled modules.
# Review any diff here as a change to the public API.
defmodule TermUI.WidgetAPITest do
  use Plumbline.APICase, async: true

  public_api TermUI.Widget do
    @callback init(keyword()) :: state()
    @callback mouse(TermUI.Event.Mouse.t(), state(), dimensions()) :: {state(), [message()]}
    @callback update(TermUI.Event.t(), state()) :: {state(), [message()]}
    @callback update(TermUI.Event.t(), state(), dimensions()) :: {state(), [message()]}
    @callback view(state(), dimensions()) :: TermUI.Frame.t()
    @optional_callbacks mouse: 3
    @optional_callbacks update: 3
    @spec mouse(module(), TermUI.Event.Mouse.t(), state(), dimensions()) :: {state(), [message()]}
    @spec update(module(), TermUI.Event.t(), state(), dimensions()) :: {state(), [message()]}
    @spec view(module(), state(), dimensions()) :: TermUI.Frame.t()
    @type dimensions() :: {width :: pos_integer(), height :: pos_integer()}
    @type message() :: term()
    @type renderable() ::
            (dimensions() -> TermUI.Frame.t()) | TermUI.Frame.t() | {module(), state()}
    @type state() :: term()
  end

  public_api TermUI.Widget.AlertDialog do
    @struct dialog: :optional, type: :optional
    @type alert_type() :: :confirm | :error | :info | :warning
    @type t() :: %TermUI.Widget.AlertDialog{dialog: TermUI.Widget.Dialog.t(), type: alert_type()}
  end

  public_api TermUI.Widget.BarChart do
    @struct data: :optional, maximum: :optional, minimum: :optional, show_values: :optional
    @type datum() :: %{:label => String.t(), :value => number(), optional(:color) => atom()}
    @type t() :: %TermUI.Widget.BarChart{
            data: [datum()],
            maximum: nil | number(),
            minimum: nil | number(),
            show_values: boolean()
          }
  end

  public_api TermUI.Widget.Block do
    @spec compose(t(), TermUI.Widget.dimensions(), TermUI.Widget.renderable()) :: TermUI.Frame.t()
    @spec content_rect(t(), TermUI.Widget.dimensions()) :: TermUI.Layout.rect()
    @spec set_content(t(), String.t() | [TermUI.Frame.row()]) :: t()
    @struct border_style: :optional,
            padding: :optional,
            rows: :optional,
            style: :optional,
            title: :optional
    @type t() :: %TermUI.Widget.Block{
            border_style: TermUI.Style.t(),
            padding: non_neg_integer(),
            rows: [TermUI.Frame.row()],
            style: TermUI.Style.t(),
            title: String.t() | nil
          }
  end

  public_api TermUI.Widget.Breadcrumb do
    @function item: 1
    @spec item(iodata(), keyword()) :: item()
    @spec set_items(t(), [term()]) :: t()
    @struct current_style: :optional,
            ellipsis: :optional,
            items: :optional,
            separator: :optional,
            separator_style: :optional,
            style: :optional
    @type item() :: %{:label => String.t(), optional(:icon) => String.t()}
    @type t() :: %TermUI.Widget.Breadcrumb{
            current_style: TermUI.Style.t(),
            ellipsis: String.t(),
            items: [item()],
            separator: String.t(),
            separator_style: TermUI.Style.t(),
            style: TermUI.Style.t()
          }
  end

  public_api TermUI.Widget.Button do
    @function focus: 1
    @spec focus(t(), boolean()) :: t()
    @struct disabled: :optional,
            disabled_style: :optional,
            focus_style: :optional,
            focused: :optional,
            id: :optional,
            label: :optional,
            message: :optional,
            prefix: :optional,
            pressed: :optional,
            style: :optional,
            suffix: :optional
    @type t() :: %TermUI.Widget.Button{
            disabled: boolean(),
            disabled_style: TermUI.Style.t(),
            focus_style: TermUI.Style.t(),
            focused: boolean(),
            id: term(),
            label: String.t(),
            message: term(),
            prefix: String.t(),
            pressed: boolean(),
            style: TermUI.Style.t(),
            suffix: String.t()
          }
  end

  public_api TermUI.Widget.Canvas do
    @function draw_line: 5
    @function draw_text: 4
    @function set_char: 4
    @spec braille_resolution(t()) :: {pos_integer(), pos_integer()}
    @spec clear(t()) :: t()
    @spec clear_dot(t(), non_neg_integer(), non_neg_integer()) :: t()
    @spec draw_braille_line(t(), integer(), integer(), integer(), integer()) :: t()
    @spec draw_line(t(), integer(), integer(), integer(), integer(), String.t()) :: t()
    @spec draw_rect(t(), non_neg_integer(), non_neg_integer(), pos_integer(), pos_integer()) ::
            t()
    @spec draw_text(t(), non_neg_integer(), non_neg_integer(), iodata(), TermUI.Style.t() | nil) ::
            t()
    @spec resize(t(), pos_integer(), pos_integer()) :: t()
    @spec set_char(t(), non_neg_integer(), non_neg_integer(), String.t(), TermUI.Style.t() | nil) ::
            t()
    @spec set_dot(t(), non_neg_integer(), non_neg_integer()) :: t()
    @struct cells: :optional,
            dots: :optional,
            height: :optional,
            style: :optional,
            width: :optional
    @type t() :: %TermUI.Widget.Canvas{
            cells: map(),
            dots: MapSet.t({non_neg_integer(), non_neg_integer()}),
            height: pos_integer(),
            style: TermUI.Style.t(),
            width: pos_integer()
          }
  end

  public_api TermUI.Widget.Checkbox do
    @function focus: 1
    @spec focus(t(), boolean()) :: t()
    @spec set_checked(t(), boolean()) :: t()
    @struct checked: :optional,
            checked_icon: :optional,
            checked_style: :optional,
            disabled: :optional,
            disabled_style: :optional,
            focus_style: :optional,
            focused: :optional,
            id: :optional,
            label: :optional,
            show_brackets: :optional,
            style: :optional,
            unchecked_icon: :optional
    @type t() :: %TermUI.Widget.Checkbox{
            checked: boolean(),
            checked_icon: String.t(),
            checked_style: TermUI.Style.t(),
            disabled: boolean(),
            disabled_style: TermUI.Style.t(),
            focus_style: TermUI.Style.t(),
            focused: boolean(),
            id: term(),
            label: String.t(),
            show_brackets: boolean(),
            style: TermUI.Style.t(),
            unchecked_icon: String.t()
          }
  end

  public_api TermUI.Widget.ClusterDashboard do
    @spec set_nodes(t(), [snapshot()]) :: t()
    @struct nodes: :optional, table: :optional, tabs: :optional
    @type snapshot() :: %{
            :node => term(),
            optional(:status) => term(),
            optional(:processes) => non_neg_integer(),
            optional(:memory) => String.t() | non_neg_integer(),
            optional(:uptime) => term()
          }
    @type t() :: %TermUI.Widget.ClusterDashboard{
            nodes: [snapshot()],
            table: TermUI.Widget.Table.t(),
            tabs: TermUI.Widget.Tabs.t()
          }
  end

  public_api TermUI.Widget.CommandPalette do
    @spec hide(t()) :: t()
    @spec show(t()) :: t()
    @struct picker: :optional, title: :optional, visible: :optional
    @type t() :: %TermUI.Widget.CommandPalette{
            picker: TermUI.Widget.PickList.t(),
            title: String.t(),
            visible: boolean()
          }
  end

  public_api TermUI.Widget.ContextMenu do
    @function action: 2
    @function action: 3
    @function separator: 0
    @function submenu: 3
    @function submenu: 4
    @spec move_to(t(), {integer(), integer()}) :: t()
    @spec placement(
            t(),
            {non_neg_integer(), non_neg_integer()},
            {non_neg_integer(), non_neg_integer()}
          ) :: TermUI.Layout.rect()
    @spec position(t()) :: {integer(), integer()}
    @struct menu: :optional, position: :optional
    @type t() :: %TermUI.Widget.ContextMenu{
            menu: TermUI.Widget.Menu.t(),
            position: {integer(), integer()}
          }
  end

  public_api TermUI.Widget.Dialog do
    @spec compose(t(), TermUI.Widget.dimensions(), TermUI.Widget.renderable()) :: TermUI.Frame.t()
    @spec content_rect(t(), TermUI.Widget.dimensions()) :: TermUI.Layout.rect()
    @spec hide(t()) :: t()
    @spec show(t()) :: t()
    @struct buttons: :optional,
            content: :optional,
            dismiss_message: :optional,
            focused: :optional,
            title: :optional,
            visible: :optional
    @type button() :: %{
            :id => term(),
            :label => String.t(),
            :message => term(),
            optional(:disabled) => boolean()
          }
    @type t() :: %TermUI.Widget.Dialog{
            buttons: [button()],
            content: [TermUI.Frame.row()],
            dismiss_message: term(),
            focused: non_neg_integer(),
            title: String.t(),
            visible: boolean()
          }
  end

  public_api TermUI.Widget.DiffViewer do
    @function compare: 2
    @function set_texts: 3
    @spec compare(String.t(), String.t(), pos_integer()) :: [row()]
    @spec set_dimensions(t(), TermUI.Widget.dimensions()) :: t()
    @spec set_texts(t(), String.t(), String.t(), pos_integer()) :: t()
    @struct context: :optional,
            dimensions: :optional,
            mode: :optional,
            new_label: :optional,
            old_label: :optional,
            page_size: :optional,
            rows: :optional,
            scroll: :optional
    @type row() :: %{
            kind: :added | :changed | :context | :fold | :header | :hunk | :removed,
            old_number: nil | pos_integer(),
            new_number: nil | pos_integer(),
            old_text: String.t() | nil,
            new_text: String.t() | nil,
            text: String.t() | nil
          }
    @type t() :: %TermUI.Widget.DiffViewer{
            context: non_neg_integer(),
            dimensions: TermUI.Widget.dimensions() | nil,
            mode: :split | :unified,
            new_label: String.t(),
            old_label: String.t(),
            page_size: pos_integer(),
            rows: [row()],
            scroll: :end | non_neg_integer() | {:end, non_neg_integer()}
          }
  end

  public_api TermUI.Widget.FormBuilder do
    @spec focused_field(t()) :: nil | term()
    @spec put_value(t(), term(), term()) :: t()
    @spec validate(t()) :: t()
    @spec validate_field(t(), term()) :: t()
    @spec validate_group(t(), term()) :: t()
    @struct active: :optional,
            error_sources: :optional,
            errors: :optional,
            fields: :optional,
            groups: :optional,
            submit_label: :optional,
            validators: :optional,
            values: :optional
    @type error_source() :: :submit | {:field, term()} | {:group, term()}
    @type field() :: %{
            :id => term(),
            :label => String.t(),
            :type => :checkbox | :select | :text,
            optional(:options) => [term()],
            optional(:required) => boolean(),
            optional(:validators) => [field_validator()]
          }
    @type field_validator() :: (term() -> :ok | {:error, String.t()})
    @type group() :: %{
            :id => term(),
            :fields => [term()],
            optional(:validators) => [values_validator()]
          }
    @type t() :: %TermUI.Widget.FormBuilder{
            active: non_neg_integer(),
            error_sources: %{optional(error_source()) => map()},
            errors: %{optional(term()) => String.t()},
            fields: [field()],
            groups: [group()],
            submit_label: String.t(),
            validators: [values_validator()],
            values: map()
          }
    @type values_validator() :: (map() ->
                                   :ok
                                   | {:error, %{optional(term()) => String.t()}}
                                   | {:error, term(), String.t()})
  end

  public_api TermUI.Widget.Gauge do
    @spec set_value(t(), number()) :: t()
    @struct label: :optional,
            maximum: :optional,
            minimum: :optional,
            orientation: :optional,
            value: :optional,
            zones: :optional
    @type t() :: %TermUI.Widget.Gauge{
            label: String.t() | nil,
            maximum: number(),
            minimum: number(),
            orientation: :horizontal | :vertical,
            value: number(),
            zones: [{number(), atom()}]
          }
  end

  public_api TermUI.Widget.Label do
    @spec set_text(t(), iodata()) :: t()
    @struct align: :optional, style: :optional, text: :optional, wrap: :optional
    @type t() :: %TermUI.Widget.Label{
            align: :center | :left | :right,
            style: TermUI.Style.t(),
            text: String.t(),
            wrap: boolean()
          }
  end

  public_api TermUI.Widget.LineChart do
    @struct colors: :optional, maximum: :optional, minimum: :optional, series: :optional
    @type t() :: %TermUI.Widget.LineChart{
            colors: [atom()],
            maximum: nil | number(),
            minimum: nil | number(),
            series: [[number()]]
          }
  end

  public_api TermUI.Widget.LineInput do
    @spec validate(t()) :: {t(), [term()]}
    @struct error: :optional,
            input: :optional,
            label: :optional,
            prompt: :optional,
            validator: :optional
    @type t() :: %TermUI.Widget.LineInput{
            error: String.t() | nil,
            input: TermUI.Widget.TextInput.t(),
            label: String.t() | nil,
            prompt: String.t(),
            validator: (String.t() -> :ok | {:error, String.t()}) | nil
          }
  end

  public_api TermUI.Widget.List do
    @spec current(t()) :: item() | nil
    @spec set_items(t(), [item()]) :: t()
    @struct cursor: :optional,
            cursor_style: :optional,
            items: :optional,
            marker: :optional,
            mode: :optional,
            offset: :optional,
            page_size: :optional,
            selected: :optional,
            selected_style: :optional,
            style: :optional
    @type item() :: term()
    @type t() :: %TermUI.Widget.List{
            cursor: non_neg_integer(),
            cursor_style: TermUI.Style.t(),
            items: [item()],
            marker: String.t(),
            mode: :multiple | :single,
            offset: non_neg_integer(),
            page_size: pos_integer(),
            selected: MapSet.t(non_neg_integer()),
            selected_style: TermUI.Style.t(),
            style: TermUI.Style.t()
          }
  end

  public_api TermUI.Widget.LogViewer do
    @spec append(t(), entry() | iodata()) :: t()
    @spec set_dimensions(t(), TermUI.Widget.dimensions()) :: t()
    @spec set_filter(t(), String.t() | nil) :: t()
    @struct dimensions: :optional,
            entries: :optional,
            filter: :optional,
            follow: :optional,
            limit: :optional,
            offset: :optional,
            page_size: :optional
    @type entry() :: %{
            :message => String.t(),
            optional(:level) => atom(),
            optional(:timestamp) => term()
          }
    @type t() :: %TermUI.Widget.LogViewer{
            dimensions: TermUI.Widget.dimensions() | nil,
            entries: [entry()],
            filter: String.t() | nil,
            follow: boolean(),
            limit: pos_integer(),
            offset: non_neg_integer(),
            page_size: pos_integer()
          }
  end

  public_api TermUI.Widget.MarkdownViewer do
    @spec append(t(), String.t()) :: t()
    @spec set_content(t(), String.t()) :: t()
    @spec set_dimensions(t(), TermUI.Widget.dimensions()) :: t()
    @struct content: :optional,
            content_limit: :optional,
            dimensions: :optional,
            document: :optional,
            elements: :optional,
            focused: :optional,
            highlight_limit: :optional,
            highlighter: :optional,
            page_size: :optional,
            scroll: :optional
    @type scroll() ::
            :end
            | non_neg_integer()
            | {:element, String.t(), integer()}
            | {:end, non_neg_integer()}
    @type t() :: %TermUI.Widget.MarkdownViewer{
            content: String.t(),
            content_limit: pos_integer(),
            dimensions: TermUI.Widget.dimensions() | nil,
            document: TermUI.Markdown.Document.t(),
            elements: [TermUI.Markdown.element()],
            focused: non_neg_integer(),
            highlight_limit: pos_integer(),
            highlighter: module() | nil,
            page_size: pos_integer(),
            scroll: scroll()
          }
  end

  public_api TermUI.Widget.Menu do
    @function action: 2
    @function submenu: 3
    @spec action(term(), iodata(), keyword()) :: item()
    @spec close_all(t()) :: t()
    @spec close_submenu(t()) :: t()
    @spec current(t()) :: item() | nil
    @spec fit_overlay(
            {integer(), integer()},
            {non_neg_integer(), non_neg_integer()},
            {non_neg_integer(), non_neg_integer()}
          ) :: TermUI.Layout.rect()
    @spec fit_submenu(
            TermUI.Layout.rect(),
            {non_neg_integer(), non_neg_integer()},
            {non_neg_integer(), non_neg_integer()}
          ) :: TermUI.Layout.rect()
    @spec hide(t()) :: t()
    @spec open_path(t()) :: [term()]
    @spec open_submenu(t()) :: t()
    @spec separator() :: item()
    @spec show(t()) :: t()
    @spec submenu(term(), iodata(), [item() | term()], keyword()) :: item()
    @struct cursor: :optional,
            items: :optional,
            open_path: :optional,
            orientation: :optional,
            title: :optional,
            variant: :optional,
            visible: :optional
    @type entry() :: {item(), [term()], non_neg_integer(), non_neg_integer()}
    @type item() :: %{
            :id => term(),
            :label => String.t(),
            :kind => :action | :separator | :submenu,
            :children => [item()],
            optional(:disabled) => boolean(),
            optional(:separator) => boolean(),
            optional(:icon) => String.t() | nil,
            optional(:shortcut) => String.t() | nil,
            optional(:message) => term()
          }
    @type t() :: %TermUI.Widget.Menu{
            cursor: non_neg_integer(),
            items: [item()],
            open_path: [term()],
            orientation: :horizontal | :vertical,
            title: String.t() | nil,
            variant: :filled | :line | :plain,
            visible: boolean()
          }
  end

  public_api TermUI.Widget.PickList do
    @spec filtered(t()) :: [term()]
    @struct cursor: :optional,
            items: :optional,
            page_size: :optional,
            prompt: :optional,
            query: :optional
    @type t() :: %TermUI.Widget.PickList{
            cursor: non_neg_integer(),
            items: [term()],
            page_size: pos_integer(),
            prompt: String.t(),
            query: String.t()
          }
  end

  public_api TermUI.Widget.ProcessMonitor do
    @spec set_snapshots(t(), [snapshot()]) :: t()
    @struct descending: :optional, snapshots: :optional, sort: :optional, table: :optional
    @type snapshot() :: %{
            :pid => term(),
            optional(:name) => term(),
            optional(:memory) => non_neg_integer(),
            optional(:reductions) => non_neg_integer(),
            optional(:message_queue_len) => non_neg_integer()
          }
    @type t() :: %TermUI.Widget.ProcessMonitor{
            descending: boolean(),
            snapshots: [snapshot()],
            sort: atom(),
            table: TermUI.Widget.Table.t()
          }
  end

  public_api TermUI.Widget.Progress do
    @spec set_value(t(), number()) :: t()
    @spec tick(t()) :: t()
    @struct indeterminate: :optional,
            label: :optional,
            maximum: :optional,
            minimum: :optional,
            phase: :optional,
            show_percent: :optional,
            value: :optional
    @type t() :: %TermUI.Widget.Progress{
            indeterminate: boolean(),
            label: String.t() | nil,
            maximum: number(),
            minimum: number(),
            phase: non_neg_integer(),
            show_percent: boolean(),
            value: number()
          }
  end

  public_api TermUI.Widget.RadioGroup do
    @function focus: 1
    @function option: 2
    @spec focus(t(), boolean()) :: t()
    @spec option(term(), iodata(), keyword()) :: option()
    @spec select(t(), term()) :: t()
    @spec selected(t()) :: term()
    @struct cursor: :optional,
            disabled: :optional,
            disabled_style: :optional,
            focus_style: :optional,
            focused: :optional,
            id: :optional,
            options: :optional,
            orientation: :optional,
            selected: :optional,
            selected_icon: :optional,
            selected_style: :optional,
            show_brackets: :optional,
            style: :optional,
            unselected_icon: :optional
    @type option() :: %{:value => term(), :label => String.t(), optional(:disabled) => boolean()}
    @type t() :: %TermUI.Widget.RadioGroup{
            cursor: non_neg_integer(),
            disabled: boolean(),
            disabled_style: TermUI.Style.t(),
            focus_style: TermUI.Style.t(),
            focused: boolean(),
            id: term(),
            options: [option()],
            orientation: :horizontal | :vertical,
            selected: term(),
            selected_icon: String.t(),
            selected_style: TermUI.Style.t(),
            show_brackets: boolean(),
            style: TermUI.Style.t(),
            unselected_icon: String.t()
          }
  end

  public_api TermUI.Widget.Router do
    @function new: 3
    @function region: 5
    @spec focused?(t(), TermUI.Focus.t()) :: boolean()
    @spec mouse(
            t(),
            :none | {:ok, term(), TermUI.Event.Mouse.t()},
            term(),
            TermUI.Widget.dimensions()
          ) :: {term(), [term()]}
    @spec new(term(), module(), [term()], keyword()) :: t()
    @spec region(
            t(),
            non_neg_integer(),
            non_neg_integer(),
            pos_integer(),
            pos_integer(),
            keyword()
          ) ::
            TermUI.Mouse.Region.t()
    @spec schema() :: Zoi.schema()
    @spec update(t(), TermUI.Event.t(), term()) :: {term(), [term()]}
    @spec update(t(), TermUI.Event.t(), term(), TermUI.Widget.dimensions()) :: {term(), [term()]}
    @struct id: :required, map_message: :required, module: :required, path: :required
    @type t() :: %TermUI.Widget.Router{
            id: term(),
            map_message: (term(), term() -> term()),
            module: module(),
            path: [term()]
          }
  end

  public_api TermUI.Widget.ScrollBar do
    @spec set(t(), non_neg_integer(), non_neg_integer(), non_neg_integer()) :: t()
    @struct content_size: :optional,
            dragging: :optional,
            offset: :optional,
            orientation: :optional,
            viewport_size: :optional
    @type t() :: %TermUI.Widget.ScrollBar{
            content_size: non_neg_integer(),
            dragging: boolean(),
            offset: non_neg_integer(),
            orientation: :horizontal | :vertical,
            viewport_size: non_neg_integer()
          }
  end

  public_api TermUI.Widget.Select do
    @function focus: 1
    @function option: 2
    @spec close(t()) :: t()
    @spec focus(t(), boolean()) :: t()
    @spec open(t()) :: t()
    @spec option(term(), iodata(), keyword()) :: option()
    @spec select(t(), term()) :: t()
    @spec selected(t()) :: term()
    @spec set_options(t(), [term()]) :: t()
    @struct closed_icon: :optional,
            cursor: :optional,
            disabled: :optional,
            disabled_style: :optional,
            focus_style: :optional,
            focused: :optional,
            id: :optional,
            offset: :optional,
            open: :optional,
            open_icon: :optional,
            options: :optional,
            page_size: :optional,
            placeholder: :optional,
            selected: :optional,
            selected_style: :optional,
            style: :optional
    @type option() :: %{:value => term(), :label => String.t(), optional(:disabled) => boolean()}
    @type t() :: %TermUI.Widget.Select{
            closed_icon: String.t(),
            cursor: non_neg_integer(),
            disabled: boolean(),
            disabled_style: TermUI.Style.t(),
            focus_style: TermUI.Style.t(),
            focused: boolean(),
            id: term(),
            offset: non_neg_integer(),
            open: boolean(),
            open_icon: String.t(),
            options: [option()],
            page_size: pos_integer(),
            placeholder: String.t(),
            selected: term(),
            selected_style: TermUI.Style.t(),
            style: TermUI.Style.t()
          }
  end

  public_api TermUI.Widget.Sparkline do
    @function push: 2
    @function to_sparkline: 1
    @spec bar_characters() :: [String.t()]
    @spec natural_width(t()) :: pos_integer()
    @spec push(t(), number(), pos_integer()) :: t()
    @spec to_sparkline(term(), keyword()) :: String.t()
    @spec value_to_bar(term(), term(), term()) :: String.t()
    @struct color_ranges: :optional,
            label: :optional,
            maximum: :optional,
            minimum: :optional,
            show_range: :optional,
            style: :optional,
            values: :optional
    @type t() :: %TermUI.Widget.Sparkline{
            color_ranges: [{number(), atom()}],
            label: String.t() | nil,
            maximum: nil | number(),
            minimum: nil | number(),
            show_range: boolean(),
            style: TermUI.Style.t(),
            values: [number()]
          }
  end

  public_api TermUI.Widget.Spinner do
    @spec set_label(t(), iodata()) :: t()
    @spec tick(t()) :: t()
    @struct character_set: :optional,
            frames: :optional,
            label: :optional,
            phase: :optional,
            style: :optional
    @type t() :: %TermUI.Widget.Spinner{
            character_set: TermUI.CharacterSet.charset(),
            frames: [String.t()],
            label: String.t(),
            phase: non_neg_integer(),
            style: TermUI.Style.t()
          }
  end

  public_api TermUI.Widget.SplitPane do
    @spec collapse(t(), term()) :: t()
    @spec collapsed?(t(), term()) :: boolean()
    @spec expand(t(), term()) :: t()
    @spec focus_separator(t(), non_neg_integer()) :: t()
    @spec layout(t(), TermUI.Widget.dimensions()) :: layout()
    @spec put_pane(t(), term(), content()) :: t()
    @spec restore(t(), term()) :: {:error, restore_error()} | {:ok, t()}
    @spec serialize(t()) :: serialized_state()
    @spec toggle(t(), term()) :: t()
    @struct collapsed: :optional,
            direction: :optional,
            drag_separator: :optional,
            dragging: :optional,
            first: :optional,
            focused_separator: :optional,
            keyboard_resize: :optional,
            legacy: :optional,
            min_size: :optional,
            panes: :optional,
            ratio: :optional,
            ratios: :optional,
            second: :optional
    @type content() ::
            (TermUI.Widget.dimensions() -> TermUI.Frame.t())
            | String.t()
            | TermUI.Frame.t()
            | [TermUI.Frame.row()]
            | {module(), term()}
    @type layout() :: %{panes: [layout_entry()], separators: [separator()]}
    @type layout_entry() :: %{
            id: term(),
            index: non_neg_integer(),
            start: non_neg_integer(),
            size: non_neg_integer(),
            cross_size: pos_integer(),
            content: content()
          }
    @type pane() :: %{id: term(), content: content()}
    @type restore_error() :: :invalid_state | :pane_mismatch | {:unsupported_version, term()}
    @type separator() :: %{
            index: non_neg_integer(),
            position: non_neg_integer(),
            before_index: non_neg_integer(),
            after_index: non_neg_integer()
          }
    @type serialized_state() :: %{
            version: 1,
            mode: :legacy | :multi,
            pane_ids: [term()],
            direction: :horizontal | :vertical,
            ratios: [float()],
            collapsed: [term()],
            focused_separator: non_neg_integer(),
            min_size: pos_integer(),
            keyboard_resize: boolean()
          }
    @type t() :: %TermUI.Widget.SplitPane{
            collapsed: [term()],
            direction: :horizontal | :vertical,
            drag_separator: nil | non_neg_integer(),
            dragging: boolean(),
            first: content(),
            focused_separator: non_neg_integer(),
            keyboard_resize: boolean(),
            legacy: boolean(),
            min_size: pos_integer(),
            panes: [pane()],
            ratio: float(),
            ratios: [float()],
            second: content()
          }
  end

  public_api TermUI.Widget.Stream do
    @spec clear(t()) :: t()
    @spec offer_many(t(), Enumerable.t()) :: {t(), offer_result()}
    @spec push(t(), term()) :: t()
    @spec push_many(t(), Enumerable.t()) :: t()
    @spec reset_stats(t()) :: t()
    @spec set_dimensions(t(), TermUI.Widget.dimensions()) :: t()
    @spec set_overflow(t(), overflow()) :: t()
    @spec stats(t()) :: map()
    @struct dimensions: :optional,
            dropped_count: :optional,
            formatter: :optional,
            items: :optional,
            limit: :optional,
            offset: :optional,
            overflow: :optional,
            page_size: :optional,
            paused: :optional,
            received_count: :optional,
            rejected_count: :optional
    @type offer_result() :: %{
            accepted: non_neg_integer(),
            dropped: non_neg_integer(),
            rejected: non_neg_integer()
          }
    @type overflow() :: :drop_newest | :drop_oldest | :reject
    @type t() :: %TermUI.Widget.Stream{
            dimensions: TermUI.Widget.dimensions() | nil,
            dropped_count: non_neg_integer(),
            formatter: (term() -> iodata()),
            items: [term()],
            limit: pos_integer(),
            offset: non_neg_integer(),
            overflow: overflow(),
            page_size: pos_integer(),
            paused: boolean(),
            received_count: non_neg_integer(),
            rejected_count: non_neg_integer()
          }
  end

  public_api TermUI.Widget.StreamWidget do
    @function clear: 1
    @function init: 1
    @function offer_many: 2
    @function push: 2
    @function push_many: 2
    @function reset_stats: 1
    @function set_dimensions: 2
    @function set_overflow: 2
    @function stats: 1
    @function update: 2
    @function update: 3
    @function view: 2
  end

  public_api TermUI.Widget.SupervisionTree do
    @spec set_nodes(t(), [TermUI.Widget.TreeView.tree_node()]) :: t()
    @struct tree: :optional
    @type t() :: %TermUI.Widget.SupervisionTree{tree: TermUI.Widget.TreeView.t()}
  end

  public_api TermUI.Widget.SupervisionTreeViewer do
    @function init: 1
    @function mouse: 3
    @function set_nodes: 2
    @function update: 2
    @function view: 2
  end

  public_api TermUI.Widget.Table do
    @spec clear_selection(t()) :: t()
    @spec display_rows(t()) :: [term()]
    @spec selected_ids(t()) :: MapSet.t(term())
    @spec selected_rows(t()) :: [term()]
    @spec set_filter(t(), row_filter()) :: t()
    @spec set_rows(t(), [term()]) :: t()
    @spec set_selection(t(), Enumerable.t()) :: t()
    @spec sort_by(t(), term(), sort_direction()) :: t()
    @spec toggle_sort(t(), term()) :: t()
    @struct columns: :optional,
            cursor: :optional,
            display_rows: :optional,
            filter: :optional,
            offset: :optional,
            page_size: :optional,
            row_id: :optional,
            rows: :optional,
            selected: :optional,
            selection_mode: :optional,
            show_header: :optional,
            sort_column: :optional,
            sort_direction: :optional
    @type row_filter() :: (term() -> as_boolean(term())) | nil
    @type row_id_resolver() :: (term() -> term()) | nil | term()
    @type selection_mode() :: :multiple | :none | :single
    @type sort_direction() :: :asc | :desc | nil
    @type t() :: %TermUI.Widget.Table{
            columns: [TermUI.Widget.Table.Column.t()],
            cursor: non_neg_integer(),
            display_rows: [term()],
            filter: row_filter(),
            offset: non_neg_integer(),
            page_size: pos_integer(),
            row_id: row_id_resolver(),
            rows: [term()],
            selected: MapSet.t(term()),
            selection_mode: selection_mode(),
            show_header: boolean(),
            sort_column: nil | term(),
            sort_direction: sort_direction()
          }
  end

  public_api TermUI.Widget.Table.Column do
    @function new: 2
    @spec new(term(), iodata(), keyword()) :: t()
    @spec schema() :: Zoi.schema()
    @struct align: :optional, key: :required, label: :required, width: :optional
    @type t() :: %TermUI.Widget.Table.Column{
            align: :center | :left | :right,
            key: term(),
            label: String.t(),
            width: :auto | pos_integer()
          }
  end

  public_api TermUI.Widget.Tabs do
    @spec compose(t(), TermUI.Widget.dimensions(), TermUI.Widget.renderable()) :: TermUI.Frame.t()
    @spec content_rect(t(), TermUI.Widget.dimensions()) :: TermUI.Layout.rect()
    @spec select(t(), term()) :: t()
    @spec selected(t()) :: nil | tab()
    @struct alignment: :optional, focused: :optional, selected: :optional, tabs: :optional
    @type t() :: %TermUI.Widget.Tabs{
            alignment: :center | :left | :right,
            focused: non_neg_integer(),
            selected: non_neg_integer(),
            tabs: [tab()]
          }
    @type tab() :: %{
            :id => term(),
            :label => String.t(),
            optional(:content) => term(),
            optional(:icon) => String.t(),
            optional(:status) => String.t() | boolean(),
            optional(:shortcut) => String.t(),
            optional(:disabled) => boolean()
          }
  end

  public_api TermUI.Widget.TextArea do
    @spec set_value(t(), String.t()) :: t()
    @spec value(t()) :: String.t()
    @struct cursor: :optional,
            max_length: :optional,
            placeholder: :optional,
            selection: :optional,
            selection_style: :optional,
            value: :optional
    @type t() :: %TermUI.Widget.TextArea{
            cursor: non_neg_integer(),
            max_length: :infinity | pos_integer(),
            placeholder: String.t(),
            selection: TermUI.Selection.t(),
            selection_style: TermUI.Style.t(),
            value: String.t()
          }
  end

  public_api TermUI.Widget.TextInput do
    @spec row(t(), pos_integer()) :: {String.t(), pos_integer()}
    @spec row_spans(t(), pos_integer()) :: {TermUI.Frame.row(), pos_integer()}
    @struct cursor: :optional,
            max_length: :optional,
            placeholder: :optional,
            selection: :optional,
            selection_style: :optional,
            value: :optional
    @type t() :: %TermUI.Widget.TextInput{
            cursor: non_neg_integer(),
            max_length: :infinity | pos_integer(),
            placeholder: String.t(),
            selection: TermUI.Selection.t(),
            selection_style: TermUI.Style.t(),
            value: String.t()
          }
  end

  public_api TermUI.Widget.TextInput.Line do
    @function init: 1
    @function mouse: 3
    @function update: 2
    @function validate: 1
    @function view: 2
  end

  public_api TermUI.Widget.Toast do
    @spec tick(t(), non_neg_integer()) :: t()
    @struct duration: :optional,
            elapsed: :optional,
            expiry_token: :optional,
            id: :optional,
            message: :optional,
            type: :optional,
            visible: :optional
    @type t() :: %TermUI.Widget.Toast{
            duration: :infinity | pos_integer(),
            elapsed: non_neg_integer(),
            expiry_token: nil | reference(),
            id: term(),
            message: String.t(),
            type: toast_type(),
            visible: boolean()
          }
    @type toast_type() :: :error | :info | :success | :warning
  end

  public_api TermUI.Widget.Toast.Manager do
    @function add: 2
    @function add: 3
    @function add_with_timer: 2
    @function add_with_timer: 3
    @function new: 0
    @function replace: 3
    @function replace: 4
    @function replace_with_timer: 3
    @function replace_with_timer: 4
    @spec add(t(), iodata(), TermUI.Widget.Toast.toast_type(), keyword()) :: t()
    @spec add_with_timer(t(), iodata(), TermUI.Widget.Toast.toast_type(), keyword()) ::
            {t(), [TermUI.Command.timer_command()]}
    @spec dismiss(t(), term()) :: t()
    @spec expire(t(), term()) :: t()
    @spec new(keyword()) :: t()
    @spec replace(t(), term(), iodata(), TermUI.Widget.Toast.toast_type(), keyword()) :: t()
    @spec replace_with_timer(t(), term(), iodata(), TermUI.Widget.Toast.toast_type(), keyword()) ::
            {t(), [TermUI.Command.timer_command()]}
    @spec set_limit(t(), pos_integer()) :: t()
    @spec tick(t(), non_neg_integer()) :: t()
    @struct id: :optional, limit: :optional, toasts: :optional
    @type expiry_message() ::
            {:term_ui_toast_expire, manager_id :: term(), toast_id :: term(), reference()}
    @type t() :: %TermUI.Widget.Toast.Manager{
            id: term(),
            limit: pos_integer(),
            toasts: [TermUI.Widget.Toast.t()]
          }
  end

  public_api TermUI.Widget.Toggle do
    @function focus: 1
    @spec focus(t(), boolean()) :: t()
    @spec set_checked(t(), boolean()) :: t()
    @struct checked: :optional,
            disabled: :optional,
            disabled_style: :optional,
            focus_style: :optional,
            focused: :optional,
            id: :optional,
            label: :optional,
            off_text: :optional,
            on_style: :optional,
            on_text: :optional,
            style: :optional
    @type t() :: %TermUI.Widget.Toggle{
            checked: boolean(),
            disabled: boolean(),
            disabled_style: TermUI.Style.t(),
            focus_style: TermUI.Style.t(),
            focused: boolean(),
            id: term(),
            label: String.t(),
            off_text: String.t(),
            on_style: TermUI.Style.t(),
            on_text: String.t(),
            style: TermUI.Style.t()
          }
  end

  public_api TermUI.Widget.TreeView do
    @function branch: 3
    @function leaf: 2
    @spec branch(term(), iodata(), [tree_node()], keyword()) :: tree_node()
    @spec leaf(term(), iodata(), keyword()) :: tree_node()
    @spec set_children(t(), term(), [tree_node()]) :: t()
    @spec set_nodes(t(), [tree_node()]) :: t()
    @spec visible(t()) :: [{tree_node(), non_neg_integer()}]
    @struct cursor: :optional,
            expanded: :optional,
            nodes: :optional,
            offset: :optional,
            page_size: :optional,
            selected: :optional
    @type t() :: %TermUI.Widget.TreeView{
            cursor: non_neg_integer(),
            expanded: MapSet.t(term()),
            nodes: [tree_node()],
            offset: non_neg_integer(),
            page_size: pos_integer(),
            selected: MapSet.t(term())
          }
    @type tree_node() :: %{
            :id => term(),
            :label => String.t(),
            :children => [tree_node()],
            optional(:icon) => String.t(),
            optional(:disabled) => boolean()
          }
  end

  public_api TermUI.Widget.Viewport do
    @spec content_dimensions(t()) :: {non_neg_integer(), non_neg_integer()}
    @spec geometry(t(), TermUI.Widget.dimensions()) :: geometry()
    @spec position(t()) :: {non_neg_integer(), non_neg_integer()}
    @spec scroll_into_view(
            t(),
            {non_neg_integer(), non_neg_integer()},
            TermUI.Widget.dimensions()
          ) ::
            t()
    @spec set_content(t(), String.t() | [TermUI.Frame.row()]) :: t()
    @spec set_dimensions(t(), TermUI.Widget.dimensions()) :: t()
    @struct dimensions: :optional,
            dragging: :optional,
            follow_end: :optional,
            page_size: :optional,
            rows: :optional,
            scroll_x: :optional,
            scroll_y: :optional,
            scrollbars: :optional
    @type geometry() :: %{
            content_width: non_neg_integer(),
            content_height: non_neg_integer(),
            viewport_width: pos_integer(),
            viewport_height: pos_integer(),
            max_scroll_x: non_neg_integer(),
            max_scroll_y: non_neg_integer(),
            scroll_x: non_neg_integer(),
            scroll_y: non_neg_integer(),
            visible_columns: Range.t() | nil,
            visible_rows: Range.t() | nil
          }
    @type t() :: %TermUI.Widget.Viewport{
            dimensions: TermUI.Widget.dimensions() | nil,
            dragging: :horizontal | :vertical | nil,
            follow_end: boolean(),
            page_size: pos_integer(),
            rows: [TermUI.Frame.row()],
            scroll_x: non_neg_integer(),
            scroll_y: non_neg_integer(),
            scrollbars: :both | :horizontal | :none | :vertical
          }
  end

  public_api TermUI.Widgets.Sparkline do
    @function bar_characters: 0
    @function init: 1
    @function push: 2
    @function push: 3
    @function to_sparkline: 1
    @function to_sparkline: 2
    @function update: 2
    @function value_to_bar: 3
    @function view: 2
    @spec render(keyword()) :: TermUI.Frame.t()
    @spec render_labeled(keyword()) :: TermUI.Frame.t()
  end
end
