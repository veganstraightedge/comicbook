require 'comicinfo'
require_relative 'adapter'
require_relative 'cb/archiver'
require_relative 'cb/extractor'

class ComicBook
  class CB < Adapter
    def archive options = {}
      Archiver.new(path).archive options
    end

    def extract _options = {}
      Extractor.new(path).extract
    end

    # Every file in the folder, as Entries with folder-relative paths
    # (hidden files and macOS metadata are left out)
    def entries
      files = Dir.glob(File.join(path, '**', '*')).reject { File.directory? it }

      entries = files.map do |file|
        relative = Pathname.new(file).relative_path_from(Pathname.new(path)).to_s
        ComicBook::Entry.new relative
      end

      entries.reject(&:macos_metadata?)
    end

    def read entry_path
      file_path = File.join path, entry_path
      raise Error, "No '#{entry_path}' in '#{path}'" unless File.file? file_path

      File.binread file_path
    end

    def info
      xml_path = File.join path, 'ComicInfo.xml'
      return nil unless File.exist? xml_path

      ComicInfo.load xml_path
    end
  end
end
