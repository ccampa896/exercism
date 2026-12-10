require 'logger'

# Converts numbers into raindrop sounds based on their prime factors.
class Raindrops

  RULES = {
    3 => 'Pling',
    5 => 'Plang',
    7 => 'Plong',
  }.freeze

  def self.convert(number)
    new(number).to_s
  end

  private

  attr_writer :number, :to_s
  attr_accessor :rules, :logger

  def initialize(number, rules: RULES, logger: Logger.new(IO::NULL))
    self.number = number
    self.rules = rules
    self.logger = logger

    logger.debug(
      'Initializing Raindrop with number=%<number>p, rules=%<rules>p' % {
        number:,
         rules:,
      }
    )
    self.to_s = sound_or_number.to_s
  end

  def chord
    @chord ||= rules.each_with_object(+'') do |(divisor, note), chord|
      next unless (number % divisor).zero?

      logger.debug(
        'Rule matched: %<number>p divisible by %<divisor>p -> %<note>p' % {
           number:,
          divisor:,
             note:,
        }
      )
      chord << note
    end
  end

  def silence?
    chord.empty?
  end

  def sound_or_number
    silence? ? number : chord
  end

  public

  attr_reader :number, :to_s

  # Delegates integer conversion to any object responding to #to_i
  def to_i
    number.to_i
  end

  # Numeric type coercion (Double-Dispatch for math operations)
  def coerce(other_number)
    [other_number, number]
  end

end

# CLIENT SCRIPT & CLI LOGGING CONTROL
# Examples:
#   ruby raindrops.rb                                 # Prints help screen
#   ruby raindrops.rb 15 28 3/1                       # Converts (logs off)
#   seq 1 15 | ruby raindrops.rb                      # Reads piped input
#   ruby raindrops.rb 15 --log-level info             # Audit to stderr
#   ruby raindrops.rb 15 --log-level debug            # Forensics to stderr
#   ruby raindrops.rb 15.7 --log-level debug --log-target audit.log
if $PROGRAM_NAME == __FILE__
  require 'optparse'

  options = {
     level: Logger::WARN,
    target: $stderr,
  }

  parser = OptionParser.new do |option_parser|
    option_parser.banner =
      'Usage: ruby raindrops.rb [options] [NUMBER ...]'

    option_parser.on(
      '--log-level LEVEL',
      %w[debug info warn error fatal],
      'Set log level (debug, info, warn, error, fatal)'
    ) do |level|
      options[:level] = Logger.const_get(level.upcase)
    end

    option_parser.on(
      '--log-target TARGET',
      'Set log output target (stdout, stderr, or file path)'
    ) do |target|
      options[:target] = case target.downcase
                         when 'stdout' then $stdout
                         when 'stderr' then $stderr
                         else target
                         end
    end

    option_parser.on('-h', '--help', 'Prints this help') do
      puts option_parser
      exit
    end
  end

  parser.parse!

  inputs = if ARGV.any?
             ARGV
           elsif $stdin.tty?
             []
           else
             $stdin.read.split
           end

  if inputs.empty?
    puts parser
    exit
  end

  logger = Logger.new(options[:target], progname: 'RaindropsAudit')
  logger.level = options[:level]
  logger.formatter = proc do |severity, _datetime, progname, message|
    "[%<progname>s] %<severity>-5s : %<message>s\n" %
      {progname:, severity:, message:}
  end

  logger.info('Starting Raindrops CLI execution...')

  inputs.each do |argument|
    number = begin
      Integer(argument, exception: false) ||
        Float(argument, exception: false) ||
        Rational(argument, exception: false)
    rescue ZeroDivisionError
      nil
    end

    unless number
      logger.warn('Skipping invalid numeric input: %<argument>p' % {argument:})
      next
    end

    drop = Raindrops.new(number, logger:)
    puts '%<number>s => %<drop>s' % {number:, drop:}

    logger.info('Converted %<number>p to %<drop>p' % {number:, drop:})
    logger.debug(
      'Audit -> raw: %<raw>p (%<type>s), to_i: %<integer>p' % {
            raw: drop.number,
           type: drop.number.class,
        integer: drop.to_i,
      }
    )
  end

end
