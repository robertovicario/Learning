# =========================
# Dependencies
# =========================

gem "cff", "1.3.0"
require "cff"

# =========================
# Code
# =========================

lines = CFF::File.read(ARGV.fetch(0)).to_bibtex.lines
puts lines.first, lines[1...-1].map { |line| "    #{line}" }, lines.last

# -------------------------