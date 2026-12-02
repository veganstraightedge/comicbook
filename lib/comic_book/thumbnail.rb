class ComicBook
  # A JPEG of an image, scaled down so its longest side is at most a given size.
  # Made with libvips (ruby-vips), which PDF support already needs.
  class Thumbnail
    # How good a thumbnail JPEG is, from 1 (smallest) to 100 (best)
    QUALITY = 80

    def initialize image_data
      @image_data = image_data
    end

    # A smaller image keeps its size; it is never scaled up
    def jpeg longest_side:
      require_vips!

      image = Vips::Image.thumbnail_buffer image_data, longest_side, height: longest_side, size: :down
      image.jpegsave_buffer Q: QUALITY
    end

    private

    attr_reader :image_data

    def require_vips!
      require 'vips'
    rescue LoadError
      raise ComicBook::Error,
            'Thumbnails require libvips. ' \
            'Install with: brew install vips (macOS) or apt install libvips-dev (Linux)'
    end
  end
end
