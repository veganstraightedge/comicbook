require 'spec_helper'

RSpec.describe ComicBook::CLIHelpers do
  let(:temp_dir)    { Dir.mktmpdir }
  let(:archive)     { File.join temp_dir, 'with_comicinfo.cbr' }
  let(:destination) { File.join temp_dir, 'out' }

  after do
    FileUtils.rm_rf temp_dir
  end

  before do
    load_fixture('cbr/with_comicinfo.cbr').copy_to archive
  end

  describe '.unar_extract' do
    it 'extracts every member' do
      described_class.unar_extract archive, destination

      expect(Dir.children(destination).size).to be > 1
    end

    it 'extracts only the members asked for' do
      described_class.unar_extract archive, destination, only: ['ComicInfo.xml']

      expect(Dir.children(destination)).to eq ['ComicInfo.xml']
    end
  end
end
