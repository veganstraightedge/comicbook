class ComicBook
  class EPUB < Adapter
    # Writes an EPUB's pages into a folder as page_001.jpg, page_002.png, ... in reading order,
    # so the folder can be archived as a comic. Nothing else in the EPUB is written.
    class Extractor
      def initialize epub_path
        @epub_path = File.expand_path epub_path
      end

      def extract options = {}
        extension       = options.fetch :extension, :cb
        delete_original = options.fetch :delete_original, false

        destination = options[:to] || determine_extract_path(extension)
        create_destination_directory destination
        write_pages destination
        cleanup_epub_file if delete_original

        destination
      end

      private

      attr_reader :epub_path

      def determine_extract_path extension
        base_name = File.basename epub_path, '.*'
        dir_name  = File.dirname  epub_path
        epub_name = base_name

        epub_name << ".#{extension}" if extension

        full_path = File.join dir_name, epub_name
        File.expand_path full_path
      end

      def create_destination_directory destination
        FileUtils.mkdir_p destination
      end

      def write_pages destination
        page_paths = Package.new(epub_path).page_paths
        zip        = CBZ.new epub_path

        page_paths.each_with_index do |page_path, index|
          file_name = page_file_name index + 1, of: page_paths.size, extension: File.extname(page_path)

          File.binwrite File.join(destination, file_name), zip.read(page_path)
        end
      end

      # page_001, page_002, ...: at least three digits, more when there are more pages, so they sort in order
      def page_file_name number, of:, extension:
        digits = [3, of.to_s.size].max

        "page_#{number.to_s.rjust(digits, '0')}#{extension}"
      end

      def cleanup_epub_file
        File.delete epub_path
      end
    end
  end
end
