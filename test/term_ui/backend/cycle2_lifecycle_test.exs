defmodule TermUI.Backend.Cycle2LifecycleTest do
  use ExUnit.Case, async: true

  alias TermUI.Backend.{Raw, SSH, TTY}
  alias TermUI.{Frame, Runtime, TerminalOutput}

  defmodule App do
    use TermUI.Elm

    def init(opts),
      do: %{owner: Keyword.fetch!(opts, :test_owner), hold: Keyword.get(opts, :hold, false)}

    def event_to_msg(_, _), do: :ignore
    def update(_, state), do: state
    def view(_), do: Frame.from_rows(["ready"], 8, 2)

    def terminate(reason, state) do
      send(state.owner, {:app_terminate, self(), reason})

      if state.hold do
        receive do
          :finish_terminate -> :ok
        after
          2000 -> raise "terminate release missing"
        end
      end
    end
  end

  test "SSH cleanup writer death closes once before or after runtime exit" do
    for hold <- [false, true] do
      owner = self()

      output = fn bytes ->
        send(owner, {:writer, self(), bytes})

        receive do
          :complete -> :ok
        after
          3000 -> {:error, :release_missing}
        end
      end

      {:ok, session} =
        SSH.start_session(App,
          output: output,
          output_timeout: 4000,
          runtime_options: [test_owner: owner, hold: hold, suppress_logger: false]
        )

      runtime = SSH.session_info(session).runtime
      session_ref = Process.monitor(session)
      runtime_ref = Process.monitor(runtime)
      complete_writer()
      complete_writer()
      Runtime.sync(runtime)
      SSH.stop_session(session)
      assert_receive {:writer, cleanup, bytes}, 1000
      assert bytes =~ "\e[?1049l"
      assert_receive {:app_terminate, ^runtime, :normal}, 1000

      if not hold do
        assert_receive {:DOWN, ^runtime_ref, :process, ^runtime, :normal}, 1000
        assert :sys.get_state(session).runtime_stopped?
      end

      :erlang.trace(session, true, [:receive])
      Process.exit(cleanup, :kill)

      if hold do
        # The session handles the writer's exit before it answers this call.
        assert_receive {:trace, ^session, :receive, {:DOWN, _, :process, ^cleanup, :killed}},
                       1000

        refute :sys.get_state(session).connected?
        assert Process.alive?(session)
        refute_received {:term_ui_ssh_closed, ^session, _}
        send(runtime, :finish_terminate)
        assert_receive {:DOWN, ^runtime_ref, :process, ^runtime, :normal}, 1000
      end

      assert_receive {:term_ui_ssh_closed, ^session, {:output_failed, {:writer_exit, :killed}}},
                     1000

      assert_receive {:DOWN, ^session_ref, :process, ^session, :normal}, 1000
      refute_received {:term_ui_ssh_closed, ^session, _}
      refute_received {:writer, _, _}
    end
  end

  test "cleanup succeeds when its primary output succeeds" do
    output =
      ExUnit.CaptureIO.capture_io(fn ->
        assert :ok = TerminalOutput.write_to_tty("cleanup")
        assert :ok = Raw.shutdown(%Raw{}, :normal)
        assert :ok = TTY.shutdown(%TTY{}, :normal)
      end)

    assert output =~ "cleanup"
    assert output =~ "\e[?25h"
  end

  defp complete_writer do
    assert_receive {:writer, worker, _bytes}, 1000
    send(worker, :complete)
  end
end
