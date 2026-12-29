defmodule TermUI.Plumbline.Acceptance do
  @moduledoc false
  @behaviour Plumbline.Plugin
  alias Plumbline.{Check, Command}

  # The Gherkin-style acceptance specifications in test/spex run outside
  # `mix test`, so the standard runs them separately.
  @impl true
  def check, do: Check.new!(:required, "acceptance", equals: 0)

  @impl true
  def command, do: Command.mix(~w(spex), :test)
end

[
  :jido,
  {:behavior,
   requirements: [
     "async worker exits stay out of handle_info",
     "message, send, timer, and clipboard commands take effect",
     "backend cleanup precedes application terminate"
   ]},
  TermUI.Plumbline.Acceptance
]
