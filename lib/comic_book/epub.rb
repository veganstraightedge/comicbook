require_relative 'adapter'
require_relative 'cbz'
require_relative 'epub/package'
require_relative 'epub/extractor'

class ComicBook
  # A comic as an EPUB: read-only.
  # The pages are the images its package document lists, in reading order (see EPUB::Package).
  # An EPUB is a ZIP, so its members are read the way a CBZ's are.
  class EPUB < Adapter
    def archive _options = {}
      raise Error, 'EPUB archiving not supported (extract it, then archive the folder)'
    end

    # Writes the pages, in reading order, as page_001.jpg, ... (see EPUB::Extractor)
    def extract options = {}
      Extractor.new(path).extract options
    end

    def entries = zip.entries
    def info = zip.info

    def read entry_path
      zip.read entry_path
    end

    def pages
      package.page_paths.map { Page.new it, File.basename(it) }
    end

    def cover_path = package.cover_path

    private

    def package = Package.new(path)
    def zip = CBZ.new(path)
  end
end
