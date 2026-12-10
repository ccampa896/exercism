module Isogram

  REGULAR_EXPRESSION = {letter: /[[:alpha:]]/}
  RE = REGULAR_EXPRESSION
  private_constant :RE

  STRATEGIES = {
    uniq_length: :isogram_with_uniq_length?,
      uniq_bang: :isogram_with_uniq_bang?,
            set: :isogram_with_set?,
  }

  DEFAULT_STRATEGY = :uniq_length

  def isogram?(phrase, strategy: DEFAULT_STRATEGY)
    method_name = STRATEGIES.fetch(strategy)
    send(method_name, phrase)
  end

  private

  def isogram_with_uniq_length?(phrase)
    letters = phrase.downcase.scan(RE[:letter])
    letters.uniq.length == letters.length
  end

  def isogram_with_uniq_bang?(phrase)
    phrase.downcase.scan(RE[:letter]).uniq!.nil?
  end

  def isogram_with_set?(phrase)
    seen = Set.new

    phrase.downcase.scan(RE[:letter]) do |letter|
      return false unless seen.add?(letter)
    end

    true
  end

end

Isogram.extend(Isogram)

if $PROGRAM_NAME == __FILE__
  require 'benchmark/ips'

  # 1. Common case: longest real English isogram (17 letters)
  short_isogram = 'subdermatoglyphic'

  # 2. Best case for short-circuiting: duplicate right at the start
  long_early_dup = 'aa' + ('-' * 5_000) + ('b'..'z').to_a.join

  # 3. Worst-case ASCII: separators and duplicate only at the very end
  long_late_dup_ascii = ('a'..'z').to_a.join('-' * 200) + 'z'

  # 4. Worst-case Unicode: 2,000 distinct letters + duplicate at the end
  unicode_letters = (0x4E00...(0x4E00 + 2_000)).map do |codepoint|
    codepoint.chr(Encoding::UTF_8)
  end.join
  long_late_dup_unicode = unicode_letters + unicode_letters[0]

  scenarios = {
    '1. Short word (17 letters)' => short_isogram,
    '2. Long string, duplicate at the START' => long_early_dup,
    '3. Long ASCII string, duplicate at the END' => long_late_dup_ascii,
    '4. Long Unicode string (2,000 letters), dup at END' =>
      long_late_dup_unicode,
  }

  scenarios.each do |title, input|
    puts "\n=== #{title} ==="

    Benchmark.ips do |benchmark|
      Isogram::STRATEGIES.each_key do |strategy|
        benchmark.report(strategy.to_s) do
          Isogram.isogram?(input, strategy:)
        end
      end

      benchmark.compare!
    end
  end

end
