require 'spec_helper'

RSpec.describe ComicBook::EPUB::Extractor do
  subject(:extractor) { described_class.new test_epub }

  let(:temp_dir)  { Dir.mktmpdir }
  let(:test_epub) { File.join temp_dir, 'fixed_layout.epub' }

  before do
    load_fixture('epub/fixed_layout.epub').copy_to test_epub
  end

  after do
    FileUtils.rm_rf temp_dir
  end

  describe '#initialize' do
    it 'stores absolute path of EPUB file' do
      expect(extractor.send(:epub_path)).to eq File.expand_path(test_epub)
    end
  end

  describe '#extract' do
    it 'extracts to a .cb folder beside the EPUB by default' do
      extract_path = extractor.extract

      expect(extract_path).to eq File.join(temp_dir, 'fixed_layout.cb')
      expect(File).to be_directory extract_path
    end

    it 'writes only the pages, numbered in reading order' do
      extract_path = extractor.extract

      expect(Dir.children(extract_path).sort).to eq %w[page_001.jpg page_002.png page_003.gif]
    end

    it 'keeps each page as it was' do
      extract_path = extractor.extract

      expect(File.binread(File.join(extract_path, 'page_001.jpg'))).to eq load_fixture('originals/simple/page1.jpg').binread
      expect(File.binread(File.join(extract_path, 'page_002.png'))).to eq load_fixture('originals/simple/page2.png').binread
      expect(File.binread(File.join(extract_path, 'page_003.gif'))).to eq load_fixture('originals/simple/page3.gif').binread
    end

    it 'extracts to custom destination folder' do
      custom_dest = File.join temp_dir, 'custom'

      expect(extractor.extract(to: custom_dest)).to eq custom_dest
      expect(File).to exist File.join(custom_dest, 'page_001.jpg')
    end

    it 'extracts to a folder with custom extension' do
      expect(File.extname(extractor.extract(extension: :folder))).to eq '.folder'
    end

    it 'deletes original EPUB when delete_original is true' do
      extractor.extract delete_original: true

      expect(File).not_to exist test_epub
    end

    it 'preserves original EPUB when delete_original is false' do
      extractor.extract delete_original: false

      expect(File).to exist test_epub
    end
  end
end
