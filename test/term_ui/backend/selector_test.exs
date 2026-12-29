defmodule TermUI.Backend.SelectorTest do
  use ExUnit.Case, async: true

  import ExUnit.CaptureLog
  import TermUI.Backend.SelectorTestHelpers

  alias TermUI.Backend.Selector

  # Each test replaces the shell call, so the test VM's terminal stays in its current mode.
  defp shell_returning(result, opts \\ [signals_api?: true]) do
    owner = self()

    Keyword.put(opts, :shell_start, fn argument ->
      send(owner, {:shell_start, argument})
      result
    end)
  end

  test "documents its selection functions and result types while staying hidden" do
    {:docs_v1, _, :elixir, _, module_doc, _, docs} = Code.fetch_docs(Selector)
    assert module_doc == :hidden

    for arity <- [0, 1] do
      assert {{:function, :select, ^arity}, _, _, doc, _} =
               List.keyfind(docs, {:function, :select, arity}, 0)

      assert doc not in [:none, :hidden]
    end

    for type <- [:selection_result, :raw_state, :capabilities, :color_depth] do
      assert List.keyfind(docs, {:type, type, 0}, 0), "#{type} type should be defined"
    end
  end

  test "a started raw-mode session selects raw mode with that session" do
    assert {:raw, %{raw_mode_started: true, raw_mode_session: :otp_signals}} =
             Selector.try_raw_mode(shell_returning(:ok))

    assert_received {:shell_start, {:noshell, %{mode: :raw, signals: false}}}
  end

  test "an interactive shell that is already running selects TTY mode" do
    # Detects the OTP signals API. A shell error never reaches the native fallback.
    assert {:tty, capabilities} =
             Selector.try_raw_mode(shell_returning({:error, :already_started}, []))

    assert_received {:shell_start, {:noshell, _mode}}
    assert_valid_capabilities(capabilities)
    refute Map.has_key?(capabilities, :raw_mode_error)
  end

  test "another raw-mode failure selects TTY mode and keeps the reason" do
    assert {:tty, capabilities} = Selector.attempt_raw_mode(shell_returning({:error, :enotty}))
    assert capabilities.raw_mode_error == :enotty
    assert_valid_capabilities(Map.delete(capabilities, :raw_mode_error))
  end

  test "an explicit module selects that backend and logs the choice" do
    log =
      capture_log(fn ->
        assert Selector.select(TermUI.Backend.TTY) == {:explicit, TermUI.Backend.TTY, []}
      end)

    assert log =~ "TermUI: Using forced backend: TermUI.Backend.TTY"
  end

  test "an explicit module with options passes the options through and logs the choice" do
    opts = [line_mode: :full_redraw, alternate_screen: false]

    log =
      capture_log(fn ->
        assert Selector.select({SomeModule, opts}) == {:explicit, SomeModule, opts}
      end)

    assert log =~ "TermUI: Using forced backend: SomeModule"
  end

  test "detected capabilities contain valid colors, Unicode, dimensions, and terminal values" do
    assert_valid_capabilities(Selector.detect_capabilities())
  end
end
