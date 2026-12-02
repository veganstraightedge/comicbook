# NOTE: don't use ComicBook::Adapter.new directly
#       Inherit from it when making an adapter to formats:
#       .cb .cb7 .cba .cbr .cbt .cbz .pdf
class ComicBook
  class Adapter
    def initialize path
      @path = File.expand_path path
    end

    def archive options = {}
      raise NotImplementedError, "#{self.class} must implement #archive"
    end

    def entries
      raise NotImplementedError, "#{self.class} must implement #entries"
    end

    def extract options = {}
      raise NotImplementedError, "#{self.class} must implement #extract"
    end

    def info
      raise NotImplementedError, "#{self.class} must implement #info"
    end

    # The contents of the member at `entry_path`, as a binary String, without extracting the rest
    def read _entry_path
      raise NotImplementedError, "#{self.class} must implement #read"
    end

    # The path of the cover the format itself names, if it names one (only EPUB does)
    def cover_path = nil

    def images = entries.select(&:image?)
    def images_and_info = entries.select { it.image? || it.info? }

    def pages
      raise NotImplementedError, "#{self.class} must implement #pages"
    end

    private

    attr_reader :path
  end
end
