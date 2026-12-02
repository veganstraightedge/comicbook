require 'spec_helper'

RSpec.describe ComicBook do
  let(:temp_dir) { Dir.mktmpdir }
  let(:original_first_page) { load_fixture('originals/simple/page1.jpg').binread }

  after do
    FileUtils.rm_rf temp_dir
  end

  def copied fixture
    path = File.join temp_dir, File.basename(fixture)
    load_fixture(fixture).copy_to path
    path
  end

  def first_page_data path
    comic = described_class.load path
    comic.page_data comic.pages.first
  end

  describe '#page_data' do
    it 'reads one page of a CBZ' do
      expect(first_page_data(copied('cbz/simple.cbz'))).to eq original_first_page
    end

    it 'reads one page of a CB7' do
      expect(first_page_data(copied('cb7/simple.cb7'))).to eq original_first_page
    end

    it 'reads one page of a CBT' do
      expect(first_page_data(copied('cbt/simple.cbt'))).to eq original_first_page
    end

    it 'reads one page of a CBR' do
      expect(first_page_data(copied('cbr/simple.cbr'))).to eq original_first_page
    end

    it 'reads a page in a subfolder of a CBR' do
      comic = described_class.load copied('cbr/nested.cbr')
      page  = comic.pages.find { it.path == 'subfolder/nested.jpg' }

      expect(comic.page_data(page)).to eq original_first_page
    end

    it 'raises for a CBR page that is not there' do
      comic = described_class.load copied('cbr/simple.cbr')

      expect { comic.page_data ComicBook::Page.new('missing.jpg', 'missing.jpg') }.to raise_error ComicBook::Error
    end

    it 'renders one page of a PDF to a JPEG' do
      comic = described_class.load copied('pdf/simple.pdf')

      expect(comic.page_data(comic.pages.last)).to start_with "\xFF\xD8\xFF".b
    end

    it 'raises for a PDF page that is not there' do
      comic = described_class.load copied('pdf/simple.pdf')

      expect { comic.page_data ComicBook::Page.new('page_004.jpg', 'page_004.jpg') }.to raise_error ComicBook::Error
    end

    it 'reads one page of a folder' do
      folder = File.join temp_dir, 'simple'
      load_fixture('originals/simple/page1.jpg').copy_to File.join(folder, 'page1.jpg')

      expect(first_page_data(folder)).to eq original_first_page
    end

    it 'returns binary data' do
      expect(first_page_data(copied('cbz/simple.cbz')).encoding).to eq Encoding::BINARY
    end

    it 'raises for a page that is not there' do
      comic = described_class.load copied('cbz/simple.cbz')

      expect { comic.page_data ComicBook::Page.new('missing.jpg', 'missing.jpg') }.to raise_error ComicBook::Error
    end
  end
end
