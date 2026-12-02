require 'shellwords'
require 'comicinfo'
require_relative 'adapter'
require_relative 'cbr/extractor'

class ComicBook
  class CBR < Adapter
    def archive _options = {}
      raise Error, 'CBR archiving not supported (RAR is proprietary)'
    end

    def extract options = {}
      Extractor.new(path).extract options
    end

    def entries
      CLIHelpers.lsar_list(path).map { ComicBook::Entry.new it }.reject(&:macos_metadata?)
    end

    # Only this member is extracted, into a temporary folder.
    # In a solid archive the members before it are decompressed on the way to it.
    def read entry_path
      raise Error, "No '#{entry_path}' in '#{path}'" unless CLIHelpers.lsar_list(path).include? entry_path

      Dir.mktmpdir do |temp_dir|
        CLIHelpers.unar_extract path, temp_dir, only: [entry_path]
        File.binread File.join(temp_dir, entry_path)
      end
    end

    # Only ComicInfo.xml is extracted, not the pages
    def info
      entries = CLIHelpers.lsar_list path
      return nil unless entries.include? 'ComicInfo.xml'

      Dir.mktmpdir do |temp_dir|
        CLIHelpers.unar_extract path, temp_dir, only: ['ComicInfo.xml']
        xml_path = File.join temp_dir, 'ComicInfo.xml'
        return nil unless File.exist? xml_path

        ComicInfo.load xml_path
      end
    end
  end
end
