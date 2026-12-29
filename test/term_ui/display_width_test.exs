defmodule TermUI.DisplayWidthTest do
  use ExUnit.Case, async: true

  alias TermUI.DisplayWidth

  describe "width/1" do
    test "combining, zero-width, and control characters have no width" do
      for char <- [
            # Combining acute accent
            "\u0301",
            # Combining grave accent
            "\u0300",
            # Zero Width Space
            "\u200B",
            # Zero Width Joiner
            "\u200D",
            # NULL
            <<0>>,
            # BEL
            <<7>>,
            # These are valid UTF-8 two-byte sequences
            "\u0080",
            "\u009F",
            # DEL character is zero-width
            <<127>>,
            # U+1AB0 - Combining Doubled Circumflex Accent
            "\u1AB0",
            # U+1DC0 - Combining Dotted Grave Accent
            "\u1DC0",
            # U+20D0 - Combining Left Harpoon Above
            "\u20D0",
            # U+FE20 - Combining Ligature Left Half
            "\uFE20",
            # U+2060 - Word Joiner
            "\u2060",
            # U+FEFF - Zero Width No-Break Space (BOM)
            "\uFEFF"
          ] do
        assert DisplayWidth.width(char) == 0, "expected width 0 for #{inspect(char)}"
      end
    end

    test "ASCII, Latin, Greek, Cyrillic, Arabic, Hebrew, Thai, and combined graphemes are single-width" do
      for char <- [
            # ASCII characters are single-width
            "A",
            "z",
            "0",
            "@",
            # space is single-width
            " ",
            # e + combining acute = é (should be 1 width total)
            "e\u0301",
            # Accented characters (precomposed)
            "é",
            "ñ",
            "ü",
            # Greek characters are single-width
            "α",
            "Ω",
            # Cyrillic characters are single-width
            "Д",
            "я",
            # Arabic characters are single-width
            "ع",
            # Hebrew characters are single-width
            "א",
            # Thai characters are single-width
            "ก"
          ] do
        assert DisplayWidth.width(char) == 1, "expected width 1 for #{inspect(char)}"
      end
    end

    test "CJK, kana, Hangul, fullwidth forms, and emoji are double-width" do
      for char <- [
            # CJK characters are double-width
            "日",
            "本",
            "語",
            "中",
            "文",
            # Hiragana is double-width
            "あ",
            "い",
            # Katakana is double-width
            "ア",
            "イ",
            # Hangul is double-width
            "한",
            "글",
            # emoji are double-width
            "😀",
            "🎉",
            # Fullwidth A
            "Ａ",
            # U+2E80 - CJK Radical Repeat
            "\u2E80",
            # U+3001 - Ideographic Comma
            "\u3001",
            # U+3000 - Ideographic Space
            "\u3000",
            # U+3100 - Bopomofo Letter B
            "\u3100",
            # U+1100 - Hangul Choseong Kiyeok
            "\u1100",
            # U+F900 - CJK Compatibility Ideograph
            "\uF900",
            # U+FFE0 - Fullwidth Cent Sign
            "\uFFE0",
            # U+FFE1 - Fullwidth Pound Sign
            "\uFFE1",
            # U+1F680 - Rocket
            "🚀",
            # U+1F900 range
            "🤖"
          ] do
        assert DisplayWidth.width(char) == 2, "expected width 2 for #{inspect(char)}"
      end
    end
  end

  test "string_width/1 sums grapheme widths" do
    for {string, width} <- [
          {"Hello", 5},
          {"World", 5},
          {"", 0},
          {"日本語", 6},
          {"中文", 4},
          {"A日B", 4},
          # combining and precomposed accents
          {"Cafe\u0301", 4},
          {"Café", 4},
          {"a\u0301\u0303", 1},
          {"😀😀", 4},
          # embedded NULL
          {"Hel" <> <<0>> <> "lo", 5},
          {"Hello世界!", 10},
          {"ＡＢＣ", 6},
          {"a\u200Db", 2},
          {"\u200B\u200C\u200D", 0},
          {"\u0301\u0302\u0303", 0}
        ] do
      assert DisplayWidth.string_width(string) == width, "for #{inspect(string)}"
    end
  end

  test "double_width?/1 and zero_width?/1 classify characters" do
    for char <- ["日", "한"], do: assert(DisplayWidth.double_width?(char))
    for char <- ["A", " ", "\u0301"], do: refute(DisplayWidth.double_width?(char))
    for char <- ["\u0301", "\u200B"], do: assert(DisplayWidth.zero_width?(char))
    for char <- ["A", " ", "日"], do: refute(DisplayWidth.zero_width?(char))
  end

  test "truncate/2 keeps whole graphemes within the width and reports the width used" do
    for {string, limit, result, width} <- [
          {"Hello World", 5, "Hello", 5},
          {"Hi", 10, "Hi", 2},
          {"日本語", 4, "日本", 4},
          # the third wide character does not fit in one remaining column
          {"日本語", 5, "日本", 4},
          {"", 10, "", 0},
          {"Hello", 0, "", 0},
          {"AB日C", 3, "AB", 2},
          {"Cafe\u0301", 3, "Caf", 3},
          {"😀😀😀", 4, "😀😀", 4},
          {"Hello", 5, "Hello", 5},
          {"日本", 1, "", 0},
          # a zero-width combining mark stays with its base character
          {"a\u0301b", 1, "a\u0301", 1}
        ] do
      assert DisplayWidth.truncate(string, limit) == {result, width},
             "for #{inspect(string)} at #{limit}"
    end
  end

  test "pad/3 pads by display width in each direction" do
    for {string, width, opts, result} <- [
          {"Hi", 5, [], "Hi   "},
          {"Hi", 5, [direction: :left], "   Hi"},
          {"Hi", 6, [direction: :center], "  Hi  "},
          # an odd remainder goes to the right
          {"Hi", 5, [direction: :center], " Hi  "},
          {"Hello", 5, [], "Hello"},
          {"Hello", 3, [], "Hello"},
          {"Hello", 0, [], "Hello"},
          {"Hi", 5, [char: "-"], "Hi---"},
          {"", 5, [], "     "},
          {"日", 4, [], "日  "},
          {"日本", 6, [], "日本  "},
          {"日", 4, [direction: :left], "  日"},
          {"日", 6, [direction: :center], "  日  "},
          {"e\u0301", 3, [], "e\u0301  "},
          {"😀", 4, [], "😀  "},
          # padding repeats a wide padding character per missing column
          {"A", 3, [char: "日"], "A日日"}
        ] do
      assert DisplayWidth.pad(string, width, opts) == result,
             "for #{inspect(string)} at #{width} with #{inspect(opts)}"
    end
  end
end
