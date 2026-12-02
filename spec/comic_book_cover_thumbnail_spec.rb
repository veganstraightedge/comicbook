require 'spec_helper'
require 'vips'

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

  def image_from data
    Vips::Image.new_from_buffer data, ''
  end

  describe '#cover_thumbnail' do
    let(:comic) { described_class.load copied('cbz/front_cover.cbz') }

    it 'scales the cover down to the longest side' do
      thumbnail = image_from comic.cover_thumbnail(longest_side: 100)

      expect(thumbnail.get('vips-loader')).to eq 'jpegload_buffer'
      expect(thumbnail.height).to eq 100
      expect(thumbnail.width).to be_between 64, 65
    end

    it 'is at most 600 pixels by default' do
      expect(image_from(comic.cover_thumbnail).height).to eq 600
    end

    it 'does not scale a smaller cover up' do
      expect(image_from(comic.cover_thumbnail(longest_side: 1000)).height).to eq 612
    end

    it 'is nil for a comic with no pages' do
      expect(described_class.load(copied('cbz/empty.cbz')).cover_thumbnail).to be_nil
    end
  end
end
