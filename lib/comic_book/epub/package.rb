require 'nokogiri'
require 'uri'
require 'zip'

class ComicBook
  class EPUB < Adapter
    # An EPUB's package document (the OPF file that META-INF/container.xml points to):
    # which of its images are the pages, in reading order, and which is the cover.
    class Package
      CONTAINER_PATH = 'META-INF/container.xml'.freeze
      XHTML          = 'application/xhtml+xml'.freeze

      # One file the manifest lists. `path` is where it is in the EPUB.
      Item = Data.define :id, :media_type, :path, :properties

      def initialize path
        @path = path
      end

      # The page images' paths in the EPUB, in reading order.
      #
      # These are the images the spine's pages show (an <img>, or an SVG <image>),
      # or, when they show none, every image in the manifest, in manifest order.
      # A cover that is not among them comes first.
      def page_paths
        paths = spine_image_paths
        paths = manifest_image_paths if paths.empty?
        return paths if cover_path.nil? || paths.include?(cover_path)

        [cover_path, *paths]
      end

      # The cover image's path: the manifest item with the cover-image property (EPUB 3),
      # or the one <meta name="cover"> names (EPUB 2). Nil when there is neither.
      def cover_path
        item   = manifest.find { it.properties.include? 'cover-image' }
        item ||= manifest.find { it.id == cover_id }
        return nil unless item && image?(item.path)

        item.path
      end

      private

      attr_reader :path

      def spine_image_paths
        spine_items.flat_map { images_shown_by it }.uniq
      end

      def manifest_image_paths
        manifest.map(&:path).select { image? it }
      end

      def images_shown_by item
        return [item.path] if image? item.path
        return [] unless item.media_type == XHTML

        page    = xml read(item.path)
        sources = page.xpath('//img/@src | //image/@href').map(&:value)

        sources.map { resolve it, from: item.path }.select { image? it }
      end

      def spine_items
        ids = opf.xpath('/package/spine/itemref/@idref').map(&:value)

        ids.filter_map { |id| manifest.find { it.id == id } }
      end

      def manifest
        @manifest ||= opf.xpath('/package/manifest/item').map do |item|
          Item.new id:         item['id'],
                   media_type: item['media-type'],
                   path:       resolve(item['href'].to_s, from: opf_path),
                   properties: item['properties'].to_s.split
        end
      end

      def cover_id
        opf.at_xpath('/package/metadata/meta[@name="cover"]/@content')&.value
      end

      def opf
        @opf ||= xml read(opf_path)
      end

      def opf_path
        @opf_path ||= begin
          container = xml read(CONTAINER_PATH)
          full_path = container.at_xpath('//rootfile/@full-path')&.value
          raise Error, "No package document named in '#{path}'" unless full_path

          full_path
        end
      end

      # `href` is a URL relative to the file at `from`
      def resolve href, from:
        relative = URI.decode_uri_component href.split('#').first.to_s

        Pathname.new(File.dirname(from)).join(relative).cleanpath.to_s
      end

      def read entry_path
        entry = zipfile.find_entry entry_path
        raise Error, "No '#{entry_path}' in '#{path}'" unless entry&.file?

        entry.get_input_stream.read
      end

      def zipfile
        @zipfile ||= Zip::File.open path
      end

      def image? entry_path
        ComicBook::Entry.new(entry_path).image?
      end

      def xml string
        document = Nokogiri::XML string
        document.remove_namespaces!
        document
      end
    end
  end
end
