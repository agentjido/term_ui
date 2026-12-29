defmodule TermUI.CellTest do
  use ExUnit.Case, async: true

  alias TermUI.Cell

  describe "new/1" do
    test "defaults to unstyled colors and no attributes" do
      cell = Cell.new("A")
      assert cell.char == "A"
      assert cell.fg == :default
      assert cell.bg == :default
      assert MapSet.size(cell.attrs) == 0
    end

    test "accepts named, 256-color, and RGB colors and attributes" do
      for {opts, fg, bg} <- [
            {[fg: :red], :red, :default},
            {[bg: :blue], :default, :blue},
            {[fg: 196, bg: 21], 196, 21},
            {[fg: {255, 128, 0}, bg: {0, 0, 255}], {255, 128, 0}, {0, 0, 255}}
          ] do
        cell = Cell.new("X", opts)
        assert {cell.fg, cell.bg} == {fg, bg}
      end

      cell = Cell.new("X", attrs: [:bold, :italic])
      assert :bold in cell.attrs
      assert :italic in cell.attrs
    end

    test "raises on invalid and out-of-range colors and attributes" do
      for opts <- [
            [fg: :invalid_color],
            [attrs: [:invalid_attr]],
            [fg: 256],
            [fg: {256, 0, 0}]
          ] do
        assert_raise ArgumentError, fn -> Cell.new("X", opts) end
      end
    end
  end

  test "empty/0 returns a blank unstyled cell" do
    cell = Cell.empty()
    assert cell.char == " "
    assert cell.fg == :default
    assert cell.bg == :default
    assert MapSet.size(cell.attrs) == 0
  end

  test "equal?/2 compares character, colors, attributes, width, and placeholder state" do
    assert Cell.equal?(
             Cell.new("A", fg: :red, attrs: [:bold]),
             Cell.new("A", fg: :red, attrs: [:bold])
           )

    assert Cell.equal?(Cell.empty(), Cell.empty())
    cell = Cell.new("A")

    for {left, right} <- [
          {cell, Cell.new("B")},
          {Cell.new("A", fg: :red), Cell.new("A", fg: :blue)},
          {Cell.new("A", bg: :red), Cell.new("A", bg: :blue)},
          {Cell.new("A", attrs: [:bold]), Cell.new("A", attrs: [:italic])},
          {cell, %{cell | width: 2}},
          {cell, %{cell | wide_placeholder: true}}
        ] do
      refute Cell.equal?(left, right)
    end
  end

  test "empty?/1 is true only without a character, color, or attribute" do
    assert Cell.empty?(Cell.empty())
    refute Cell.empty?(Cell.new("A"))
    refute Cell.empty?(%Cell{char: " ", fg: :red, bg: :default, attrs: MapSet.new()})
    refute Cell.empty?(%Cell{char: " ", fg: :default, bg: :default, attrs: MapSet.new([:bold])})
  end

  test "put functions change one field and keep the rest" do
    cell = Cell.new("A", fg: :red)
    assert %{char: "B", fg: :red} = Cell.put_char(cell, "B")
    assert Cell.put_fg(Cell.new("A"), :green).fg == :green
    assert Cell.put_bg(Cell.new("A"), :yellow).bg == :yellow
  end

  test "attributes can be added once, removed, and queried" do
    cell = Cell.add_attr(Cell.new("A"), :bold)
    assert :bold in cell.attrs
    assert MapSet.size(Cell.add_attr(cell, :bold).attrs) == 1
    assert Cell.has_attr?(cell, :bold)
    refute Cell.has_attr?(Cell.new("A"), :bold)

    removed = Cell.remove_attr(Cell.new("A", attrs: [:bold, :italic]), :bold)
    refute :bold in removed.attrs
    assert :italic in removed.attrs
  end

  test "lists named colors and valid attributes" do
    colors = Cell.named_colors()
    assert Enum.all?([:red, :green, :blue, :bright_white], &(&1 in colors))

    attrs = Cell.valid_attributes()
    assert Enum.all?([:bold, :italic, :underline, :strikethrough], &(&1 in attrs))
  end

  describe "character sanitization" do
    test "keeps printable graphemes, including combined and joined sequences" do
      for char <- [
            "A",
            " ",
            "世",
            "🎉",
            "é",
            # e + combining acute accent
            "e\u0301",
            # a + combining acute + combining tilde
            "a\u0301\u0303",
            # regional indicator flag
            "\u{1F1FA}\u{1F1F8}",
            # waving hand + skin tone modifier
            "\u{1F44B}\u{1F3FD}",
            # man, woman, and girl joined by ZWJ
            "\u{1F468}\u200D\u{1F469}\u200D\u{1F467}",
            # digit one + variation selector + combining enclosing keycap
            "1\uFE0F\u20E3"
          ] do
        assert Cell.new(char).char == char
      end
    end

    test "replaces control, escape, bidirectional, and non-character input with a blank" do
      for char <-
            [
              # CSI clear screen and OSC window title
              "\e[2J",
              "\e]2;malicious\x07",
              # C0 controls, DEL, and C1 CSI
              "\x00",
              "\x07",
              "\x08",
              "\t",
              "\n",
              "\r",
              "\x7F",
              <<0x9B>>,
              # bidirectional embeddings, overrides, and isolates
              "\u202A",
              "\u202B",
              "\u202C",
              "\u202D",
              "\u202E",
              "\u2066",
              "\u2067",
              "\u2068",
              "\u2069",
              # non-characters, including one inside the U+FDD0..U+FDEF range
              "\uFFFE",
              "\uFFFF",
              "\uFDD0",
              "\uFDD8",
              "\uFDEF"
            ] do
        assert Cell.new(char).char == " ", "expected #{inspect(char)} to become a blank"
      end

      assert Cell.put_char(Cell.new("A"), "\e[2J").char == " "
    end

    test "keeps the first printable grapheme after stripping unsafe content" do
      for {input, char} <- [
            {"\e[31mRed", "R"},
            {"A\e[0mB", "A"},
            {"\x00\x01\x02X\x03\x04", "X"},
            {"Hello\u202EWorld", "H"},
            {"A\uFFFEB", "A"}
          ] do
        assert Cell.new(input).char == char
      end
    end
  end

  describe "wide character support" do
    test "ASCII, space, and empty cells are one column wide" do
      for cell <- [Cell.new("A"), Cell.new(" "), Cell.empty()] do
        assert Cell.width(cell) == 1
        refute Cell.wide?(cell)
      end
    end

    test "CJK, emoji, Hangul, Hiragana, and fullwidth ASCII are two columns wide" do
      for char <- ["日", "😀", "한", "あ", "Ａ"] do
        cell = Cell.new(char)
        assert Cell.width(cell) == 2
        assert Cell.wide?(cell)
      end
    end

    test "wide_placeholder creates a styled zero-width placeholder" do
      primary = Cell.new("日", fg: :red)
      placeholder = Cell.wide_placeholder(primary)

      assert placeholder.char == ""
      assert placeholder.fg == :red
      assert placeholder.width == 0
      assert Cell.wide_placeholder?(placeholder)
      refute Cell.wide_placeholder?(primary)
    end
  end
end
