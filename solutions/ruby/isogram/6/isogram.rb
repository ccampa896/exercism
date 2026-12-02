module Isogram

  def isogram?(phrase)
    letters = phrase.downcase.scan(/[[:alpha:]]/)
    letters.uniq.length == letters.length
  end

end

Isogram.extend(Isogram)

if $PROGRAM_NAME == __FILE__
  require 'benchmark'

  module IsogramBench
    extend self

    # Variation mentioned by mentor: single-pass check with uniq!
    def with_uniq_bang(phrase)
      phrase.downcase.scan(/[[:alpha:]]/).uniq!.nil?
    end

    # Previous iteration: streaming (scan with block) + Set#add? (short-circuiting)
    def with_set(phrase)
      seen = Set.new

      phrase.downcase.scan(/[[:alpha:]]/) do |letter|
        return false unless seen.add?(letter)
      end

      true
    end
  end

  # 1. Common case: longest real English isogram (17 letters)
  short_isogram = 'subdermatoglyphic'

  # 2. Best case for short-circuiting: duplicate right at the start of a long string
  long_early_dup = 'aa' + ('-' * 5_000) + ('b'..'z').to_a.join

  # 3. Worst-case ASCII: long string with separators and duplicate only at the very end
  long_late_dup_ascii = ('a'..'z').to_a.join('-' * 200) + 'z'

  # 4. Worst-case Unicode: 2,000 distinct letters (ideographs) + duplicate at the end
  unicode_letters = (0x4E00...(0x4E00 + 2_000)).map { |cp| cp.chr(Encoding::UTF_8) }.join
  long_late_dup_unicode = unicode_letters + unicode_letters[0]

  scenarios = [
    ['1. Short word (17 letters) - 50,000x', short_isogram, 50_000],
    ['2. Long string, duplicate at the START - 2,000x', long_early_dup, 2_000],
    ['3. Long ASCII string, duplicate at the END - 2,000x', long_late_dup_ascii, 2_000],
    ['4. Long Unicode string (2,000 letters), dup at the END - 500x', long_late_dup_unicode, 500],
  ]

  scenarios.each do |title, input, iterations|
    puts "\n=== #{title} ==="

    Benchmark.bmbm(12) do |x|
      x.report('uniq+length:') { iterations.times { Isogram.isogram?(input) } }
      x.report('uniq!.nil?:')  { iterations.times { IsogramBench.with_uniq_bang(input) } }
      x.report('scan+Set:')    { iterations.times { IsogramBench.with_set(input) } }
    end
  end

end
