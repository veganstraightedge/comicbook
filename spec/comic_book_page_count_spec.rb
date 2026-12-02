require 'spec_helper'

RSpec.describe ComicBook do
  let(:temp_dir) { Dir.mktmpdir }

  after do
    FileUtils.rm_rf temp_dir
  end

  def copied fixture
    path = File.join temp_dir, File.basename(fixture)
    load_fixture(fixture).copy_to path
    path
  end

  describe '#page_count' do
    it 'counts the pages of a CBZ' do
      expect(described_class.load(copied('cbz/simple.cbz')).page_count).to eq 3
    end

    it 'counts the pages of a CB7' do
      expect(described_class.load(copied('cb7/simple.cb7')).page_count).to eq 3
    end

    it 'counts the pages of a CBT' do
      expect(described_class.load(copied('cbt/simple.cbt')).page_count).to eq 3
    end

    it 'counts the pages of a CBR' do
      expect(described_class.load(copied('cbr/simple.cbr')).page_count).to eq 3
    end

    it 'counts the pages of a PDF' do
      expect(described_class.load(copied('pdf/simple.pdf')).page_count).to eq 3
    end

    it 'counts the pages of a folder' do
      folder = File.join temp_dir, 'simple'
      %w[page1.jpg page2.png page3.gif].each do |name|
        load_fixture("originals/simple/#{name}").copy_to File.join(folder, name)
      end

      expect(described_class.load(folder).page_count).to eq 3
    end

    it 'leaves out files that are not pages' do
      expect(described_class.load(copied('cbz/front_cover.cbz')).page_count).to eq 3
    end
  end
end
