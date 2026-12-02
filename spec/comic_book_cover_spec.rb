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

  describe '#cover_page' do
    it 'is the first page' do
      comic = described_class.load copied('cbz/simple.cbz')

      expect(comic.cover_page.path).to eq 'simple/page1.jpg'
    end

    it 'is the page ComicInfo.xml calls the FrontCover' do
      comic = described_class.load copied('cbz/front_cover.cbz')

      expect(comic.cover_page.path).to eq 'page2.png'
    end

    it 'is nil for a comic with no pages' do
      expect(described_class.load(copied('cbz/empty.cbz')).cover_page).to be_nil
    end
  end

  describe '#cover_data' do
    it 'reads the cover image' do
      comic = described_class.load copied('cbz/front_cover.cbz')

      expect(comic.cover_data).to eq load_fixture('originals/simple/page2.png').binread
    end

    it 'is nil for a comic with no pages' do
      expect(described_class.load(copied('cbz/empty.cbz')).cover_data).to be_nil
    end
  end
end
