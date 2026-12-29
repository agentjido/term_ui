defmodule TermUI.CharacterSetEnvironmentTest do
  # These tests change the :term_ui application environment, which every runtime reads.
  use ExUnit.Case, async: false

  alias TermUI.CharacterSet

  setup do
    original = Application.fetch_env(:term_ui, :character_set)

    on_exit(fn ->
      case original do
        {:ok, value} -> Application.put_env(:term_ui, :character_set, value)
        :error -> Application.delete_env(:term_ui, :character_set)
      end
    end)
  end

  test "the current set defaults to Unicode and follows the configured set" do
    Application.delete_env(:term_ui, :character_set)
    assert CharacterSet.current() == :unicode
    assert CharacterSet.current_charset() == CharacterSet.get(:unicode)

    for character_set <- [:ascii, :unicode] do
      Application.put_env(:term_ui, :character_set, character_set)
      assert CharacterSet.current() == character_set
      assert CharacterSet.current_charset() == CharacterSet.get(character_set)
    end
  end

  test "line drawing uses ASCII characters when configured" do
    Application.put_env(:term_ui, :character_set, :ascii)

    assert CharacterSet.horizontal_line(5) == "-----"
    assert CharacterSet.vertical_line(3) == ["|", "|", "|"]
    assert CharacterSet.box_top(10) == "+--------+"
    assert CharacterSet.box_bottom(10) == "+--------+"
  end
end
