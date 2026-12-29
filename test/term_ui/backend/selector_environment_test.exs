defmodule TermUI.Backend.SelectorEnvironmentTest do
  # These tests change OS environment variables that every process reads.
  use ExUnit.Case, async: false

  alias TermUI.Backend.Selector
  import TermUI.Backend.SelectorTestHelpers

  describe "color depth detection" do
    # These tests verify the color detection logic using environment manipulation
    # Uses with_env/2 helper for environment isolation

    test "detects true_color from COLORTERM=truecolor" do
      with_env(%{"COLORTERM" => "truecolor"}, fn ->
        caps = Selector.detect_capabilities()
        assert caps.colors == :true_color
      end)
    end

    test "detects true_color from COLORTERM=24bit" do
      with_env(%{"COLORTERM" => "24bit"}, fn ->
        caps = Selector.detect_capabilities()
        assert caps.colors == :true_color
      end)
    end

    test "detects color_256 from TERM containing -256color" do
      with_env(%{"COLORTERM" => nil, "TERM" => "xterm-256color"}, fn ->
        caps = Selector.detect_capabilities()
        assert caps.colors == :color_256
      end)
    end

    test "detects true_color from TERM containing -direct" do
      with_env(%{"COLORTERM" => nil, "TERM" => "xterm-direct"}, fn ->
        caps = Selector.detect_capabilities()
        assert caps.colors == :true_color
      end)
    end

    test "detects color_16 from basic terminal TERM" do
      with_env(%{"COLORTERM" => nil, "TERM" => "xterm"}, fn ->
        caps = Selector.detect_capabilities()
        assert caps.colors == :color_16
      end)
    end

    test "falls back to monochrome when TERM is empty" do
      with_env(%{"COLORTERM" => nil, "TERM" => nil}, fn ->
        caps = Selector.detect_capabilities()
        assert caps.colors == :monochrome
      end)
    end

    test "COLORTERM takes priority over TERM" do
      # Even with xterm (which would be color_16), truecolor COLORTERM wins
      with_env(%{"COLORTERM" => "truecolor", "TERM" => "xterm"}, fn ->
        caps = Selector.detect_capabilities()
        assert caps.colors == :true_color
      end)
    end
  end

  describe "basic terminal type detection" do
    # Tests for all 13 terminal types supported by basic_terminal?/1

    @basic_terminals ~w(xterm screen tmux vt100 vt220 linux rxvt ansi cygwin putty konsole gnome eterm)

    test "detects all supported basic terminal types" do
      for terminal <- @basic_terminals do
        with_env(%{"COLORTERM" => nil, "TERM" => terminal}, fn ->
          caps = Selector.detect_capabilities()

          assert caps.colors == :color_16,
                 "Expected #{terminal} to be detected as color_16, got #{caps.colors}"
        end)
      end
    end

    test "detects terminal types with suffixes" do
      # Test that terminal types with common suffixes are still detected
      test_cases = [
        {"xterm-256color", :color_256},
        {"screen-256color", :color_256},
        {"tmux-256color", :color_256},
        {"rxvt-unicode", :color_16},
        {"gnome-terminal", :color_16}
      ]

      for {terminal, expected} <- test_cases do
        with_env(%{"COLORTERM" => nil, "TERM" => terminal}, fn ->
          caps = Selector.detect_capabilities()

          assert caps.colors == expected,
                 "Expected #{terminal} to be detected as #{expected}, got #{caps.colors}"
        end)
      end
    end

    test "detects terminal types with prefixes" do
      # Test that terminal types can be detected when they appear as substrings
      test_cases = [
        "my-xterm-custom",
        "custom-screen",
        "linux-console"
      ]

      for terminal <- test_cases do
        with_env(%{"COLORTERM" => nil, "TERM" => terminal}, fn ->
          caps = Selector.detect_capabilities()

          assert caps.colors == :color_16,
                 "Expected #{terminal} to be detected as color_16, got #{caps.colors}"
        end)
      end
    end

    test "returns monochrome for unknown terminal types" do
      unknown_terminals = ["dumb", "unknown", "weird-terminal", ""]

      for terminal <- unknown_terminals do
        with_env(%{"COLORTERM" => nil, "TERM" => terminal}, fn ->
          caps = Selector.detect_capabilities()

          assert caps.colors == :monochrome,
                 "Expected #{inspect(terminal)} to be detected as monochrome, got #{caps.colors}"
        end)
      end
    end
  end

  describe "unicode detection" do
    # Uses with_env/2 helper for environment isolation

    test "detects unicode from LANG containing UTF-8" do
      with_env(%{"LC_ALL" => nil, "LC_CTYPE" => nil, "LANG" => "en_US.UTF-8"}, fn ->
        caps = Selector.detect_capabilities()
        assert caps.unicode == true
      end)
    end

    test "detects unicode from LC_ALL taking priority over LANG" do
      with_env(%{"LC_ALL" => "en_US.UTF-8", "LC_CTYPE" => nil, "LANG" => "C"}, fn ->
        caps = Selector.detect_capabilities()
        assert caps.unicode == true
      end)
    end

    test "detects unicode from LC_CTYPE taking priority over LANG" do
      with_env(%{"LC_ALL" => nil, "LC_CTYPE" => "en_US.UTF-8", "LANG" => "C"}, fn ->
        caps = Selector.detect_capabilities()
        assert caps.unicode == true
      end)
    end

    test "LC_ALL takes priority over LC_CTYPE" do
      with_env(%{"LC_ALL" => "en_US.UTF-8", "LC_CTYPE" => "C", "LANG" => "C"}, fn ->
        caps = Selector.detect_capabilities()
        assert caps.unicode == true
      end)
    end

    test "returns false when no UTF locale is set" do
      with_env(%{"LC_ALL" => nil, "LC_CTYPE" => nil, "LANG" => "C"}, fn ->
        caps = Selector.detect_capabilities()
        assert caps.unicode == false
      end)
    end

    test "handles case-insensitive UTF-8 detection" do
      # Some systems use lowercase utf-8
      with_env(%{"LC_ALL" => nil, "LC_CTYPE" => nil, "LANG" => "en_US.utf-8"}, fn ->
        caps = Selector.detect_capabilities()
        assert caps.unicode == true
      end)
    end

    test "handles UTF8 without hyphen" do
      with_env(%{"LC_ALL" => nil, "LC_CTYPE" => nil, "LANG" => "en_US.UTF8"}, fn ->
        caps = Selector.detect_capabilities()
        assert caps.unicode == true
      end)
    end
  end
end
