require_relative 'adapter'
require_relative 'pdf/extractor'

class ComicBook
  class PDF < Adapter
    def archive _options = {}
      raise Error, 'PDF archiving not supported (use extract to convert PDF pages to images)'
    end

    def extract options = {}
      require_vips!
      Extractor.new(path).extract options
    end

    def info = nil

    # One page rendered to a JPEG at the default 300 DPI, in memory.
    # `entry_path` is the page's synthetic name, page_001.jpg for the first page.
    def read entry_path
      index = pages.index { it.path == entry_path }
      raise Error, "No '#{entry_path}' in '#{path}'" unless index

      image = Vips::Image.new_from_file path, page: index, dpi: Extractor::DEFAULT_DPI
      image.jpegsave_buffer
    end

    def pages
      require_vips!
      image = Vips::Image.new_from_file path
      count = image.get 'n-pages'

      (1..count).map do |page_number|
        name = format('page_%03d.jpg', page_number)

        ComicBook::Page.new name, name
      end
    rescue StandardError => e
      raise unless e.class.name == 'Vips::Error' # rubocop:disable Style/ClassEqualityComparison

      []
    end

    private

    def require_vips!
      require 'vips'
    rescue LoadError
      raise ComicBook::Error,
            'PDF support requires libvips. ' \
            'Install with: brew install vips (macOS) or apt install libvips-dev (Linux)'
    end
  end
end
