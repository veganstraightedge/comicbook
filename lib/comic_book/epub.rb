require_relative 'adapter'
require_relative 'epub/package'

class ComicBook
  # A comic as an EPUB: read-only.
  # The pages are the images its package document lists, in reading order (see EPUB::Package).
  class EPUB < Adapter
  end
end
