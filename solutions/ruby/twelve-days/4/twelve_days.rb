require 'pathname'

class TwelveDays

  DEFAULT_SONG_FILE = Pathname.new(__dir__).join('song.txt')

  def self.song
    new.to_s
  end

  private

  attr_accessor :source

  def initialize(source: DEFAULT_SONG_FILE)
    self.source = source.respond_to?(:read) ? source : Pathname.new(source)
  end

  public

  def to_s
    source.read
  end

end

if $PROGRAM_NAME == __FILE__
  require 'optparse'

  source = $stdin.tty? ? TwelveDays::DEFAULT_SONG_FILE : $stdin

  OptionParser.new do |option_parser|
    option_parser.banner = 'Usage: ruby twelve_days.rb [options]'

    option_parser.on(
      '-f', '--file PATH',
      'Path to a custom lyrics file'
    ) do |path|
      source = path
    end

    option_parser.on(
      '-i', '--stdin',
      'Read lyrics from standard input'
    ) do
      source = $stdin
    end

    option_parser.on('-h', '--help', 'Prints this help') do
      puts option_parser
      exit
    end
  end.parse!

  puts TwelveDays.new(source:)

end
