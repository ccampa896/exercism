# Transcribes DNA strands into their RNA complements.
module Complement

  DNA_NUCLEOTIDES = 'GCTA'.freeze
  RNA_NUCLEOTIDES = 'CGAU'.freeze

  def self.of_dna(strand)
    strand.tr(DNA_NUCLEOTIDES, RNA_NUCLEOTIDES)
  end

end
