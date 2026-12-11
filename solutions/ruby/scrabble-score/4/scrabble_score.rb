# Calculates the Scrabble score for a collection of tiles.
class Scrabble

  TILE_SCORE = {
    'A' => 1, 'N' => 1,
    'B' => 3, 'O' => 1,
    'C' => 3, 'P' => 3,
    'D' => 2, 'Q' => 10,
    'E' => 1, 'R' => 1,
    'F' => 4, 'S' => 1,
    'G' => 2, 'T' => 1,
    'H' => 4, 'U' => 1,
    'I' => 1, 'V' => 4,
    'J' => 8, 'W' => 4,
    'K' => 5, 'X' => 8,
    'L' => 1, 'Y' => 4,
    'M' => 3, 'Z' => 10,
  }
  TILE_SCORE.default = 0
  TILE_SCORE.freeze

  private

  attr_accessor :tiles, :tile_score

  def initialize(*tiles, tile_score: TILE_SCORE)
    self.tiles = tiles.join.upcase.chars
    self.tile_score = tile_score
  end

  public

  def score
    tiles.sum(&tile_score)
  end

end

if $PROGRAM_NAME == __FILE__
  Tile = Data.define(:letter) do
    def to_s
      letter.to_s
    end
  end

  portuguese_tile_score = {
    'A' => 1, 'M' => 1,
    'B' => 3, 'N' => 3,
    'C' => 2, 'O' => 1,
    'Ç' => 3, 'P' => 2,
    'D' => 2, 'Q' => 6,
    'E' => 1, 'R' => 1,
    'F' => 4, 'S' => 1,
    'G' => 4, 'T' => 1,
    'H' => 4, 'U' => 1,
    'I' => 1, 'V' => 4,
    'J' => 5, 'X' => 8,
    'L' => 2, 'Z' => 8,
  }
  portuguese_tile_score.default = 0

  tile_objects = %w[E E I L M O S S T].map { |letter| Tile.new(letter) }

  letters_game = Scrabble.new('e', 'e', 'i', 'l', 'm', 'o', 's', 's', 't')
  tiles_game = Scrabble.new(*tile_objects)
  portuguese_game = Scrabble.new('força', tile_score: portuguese_tile_score)

  puts "String:     #{Scrabble.new('eeilmosst').score}"
  puts "Letters:    #{letters_game.score}"
  puts "Tiles:      #{tiles_game.score}"
  puts "Portuguese: #{portuguese_game.score}"

end
