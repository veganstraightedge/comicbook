require 'spec_helper'

RSpec.describe ComicBook::EPUB::Package do
  let(:temp_dir) { Dir.mktmpdir }

  after do
    FileUtils.rm_rf temp_dir
  end

  def package_of fixture
    path = File.join temp_dir, File.basename(fixture)
    load_fixture(fixture).copy_to path
    described_class.new path
  end

  context 'with a fixed-layout EPUB, whose spine pages show the images' do
    subject(:package) { package_of 'epub/fixed_layout.epub' }

    it 'lists the images in reading order, through <img> and SVG <image>' do
      expect(package.page_paths).to eq %w[OEBPS/images/c.jpg OEBPS/images/b.png OEBPS/images/a.gif]
    end

    it 'finds the cover-image' do
      expect(package.cover_path).to eq 'OEBPS/images/c.jpg'
    end
  end

  context 'with an EPUB whose spine shows no images' do
    subject(:package) { package_of 'epub/manifest_only.epub' }

    it 'lists the images in manifest order' do
      expect(package.page_paths).to eq %w[OEBPS/images/b.png OEBPS/images/a.gif OEBPS/images/c.jpg]
    end

    it 'finds the cover named by <meta name="cover">' do
      expect(package.cover_path).to eq 'OEBPS/images/c.jpg'
    end
  end
end
