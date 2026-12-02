require 'English'
require 'open3'

class ComicBook
  class CLIHelpers
    class << self
      def binary_path name
        case RUBY_PLATFORM
        when /darwin/
          File.expand_path "../vendor/macos/#{name}", __FILE__
        when /linux/
          check_linux_dependency! name
          name
        when /mingw/
          File.expand_path "../vendor/windows/#{name}", __FILE__
        else
          raise "Unsupported platform: #{RUBY_PLATFORM}"
        end
      end

      def check_linux_dependency! name
        return if system("which #{name} > /dev/null 2>&1")

        raise Error, "#{name} is not installed. Install with: sudo apt-get install unar (Ubuntu/Debian)"
      end

      def lsar_list archive_path
        bin_path = binary_path 'lsar'

        output, status = Open3.capture2e(bin_path, archive_path)

        raise Error, "lsar failed: #{output}" unless status.success?

        output.lines.drop(1).map(&:chomp).reject(&:empty?)
      end

      # Extract every member, or with `only:` just the members with those paths
      # (unar matches them as wildcard patterns)
      def unar_extract archive_path, destination, only: []
        bin_path = binary_path 'unar'

        output, status = Open3.capture2e(
          bin_path,
          '-o', destination,
          '-f',
          '-D',
          archive_path,
          *only
        )

        raise Error, "unar extraction failed: #{output}" unless status.success?

        output
      end
    end
  end
end
