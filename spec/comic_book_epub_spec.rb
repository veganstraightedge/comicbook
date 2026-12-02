require 'spec_helper'

RSpec.describe ComicBook do
  let(:temp_dir) { Dir.mktmpdir }

  after do
    FileUtils.rm_rf temp_dir
  end

  def copied fixture, as: File.basename(fixture)
    path = File.join temp_dir, as
    load_fixture(fixture).copy_to path
    path
  end

  context 'with a fixed-layout EPUB' do
    subject(:comic) { described_class.load copied('epub/fixed_layout.epub') }

    it 'is an EPUB' do
      expect(comic.type).to eq :epub
    end

    it 'lists the pages in reading order' do
      expect(comic.pages.map(&:path)).to eq %w[OEBPS/images/c.jpg OEBPS/images/b.png OEBPS/images/a.gif]
      expect(comic.pages.map(&:name)).to eq %w[c.jpg b.png a.gif]
    end

    it 'counts the pages' do
      expect(comic.page_count).to eq 3
    end

    it 'reads one page' do
      expect(comic.page_data(comic.pages[1])).to eq load_fixture('originals/simple/page2.png').binread
    end

    it 'lists its files' do
      expect(comic.files(type: :images).map(&:name)).to eq %w[a.gif b.png c.jpg]
    end

    it 'has no ComicInfo.xml' do
      expect(comic.info).to be_nil
    end
  end

  context 'with an EPUB whose cover is not its first page' do
    subject(:comic) { described_class.load copied('epub/manifest_only.epub') }

    it 'lists the pages in manifest order' do
      expect(comic.pages.map(&:name)).to eq %w[b.png a.gif c.jpg]
    end

    it 'takes the cover from the package document' do
      expect(comic.cover_page.path).to eq 'OEBPS/images/c.jpg'
      expect(comic.cover_data).to      eq load_fixture('originals/simple/page1.jpg').binread
    end
  end

  it 'converts to a CBZ by extracting, then archiving the folder' do
    epub   = described_class.load copied('epub/manifest_only.epub')
    folder = described_class.extract epub.path
    cbz    = described_class.load described_class.archive(folder, to: File.join(temp_dir, 'converted.cbz'))

    expect(cbz.type).to eq :cbz
    expect(cbz.pages.map(&:name)).to eq %w[page_001.png page_002.gif page_003.jpg]
    expect(cbz.page_data(cbz.pages.first)).to eq epub.page_data(epub.pages.first)
  end

  it 'reads an EPUB named .cbz as an EPUB' do
    comic = described_class.load copied('epub/fixed_layout.epub', as: 'comic.cbz')

    expect(comic.type).to eq :epub
  end

  it 'is a readable type, but not a writable one' do
    expect(ComicBook::TYPES).to          include :epub
    expect(ComicBook::READABLE_TYPES).to include :epub
    expect(ComicBook::WRITABLE_TYPES).not_to include :epub
  end
end
