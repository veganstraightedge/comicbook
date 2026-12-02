require 'spec_helper'
require 'comic_book/cli'
require 'tmpdir'

RSpec.describe ComicBook::CLI do
  let(:cli) { described_class.new }
  let(:temp_dir)    { Dir.mktmpdir }
  let(:cbz_file)    { File.join temp_dir, 'test.cbz' }
  let(:test_folder) { File.join temp_dir, 'test_folder' }

  after { FileUtils.rm_rf temp_dir }

  describe '.start' do
    let(:cli_instance) { instance_double described_class }

    before do
      allow(described_class).to receive(:new).and_return cli_instance
      allow(cli_instance).to receive(:start).with ['--help']
      described_class.start '--help'
    end

    it 'creates new instance and calls start' do
      expect(cli_instance).to have_received(:start).with ['--help']
    end
  end

  describe '#start' do
    context 'with help flags' do
      it 'shows help for -h' do
        expect { cli.start('-h') }.to output(/ComicBook CLI/).to_stdout
      end

      it 'shows help for --help' do
        expect { cli.start('--help') }.to output(/ComicBook CLI/).to_stdout
      end

      it 'shows help for no arguments' do
        expect { cli.start [] }.to output(/ComicBook CLI/).to_stdout
      end
    end

    context 'with version flags' do
      it 'shows version for -v' do
        expect { cli.start('-v') }.to output("#{ComicBook::VERSION}\n").to_stdout
      end

      it 'shows version for --version' do
        expect { cli.start('--version') }.to output("#{ComicBook::VERSION}\n").to_stdout
      end
    end

    context 'with unknown command' do
      it 'shows error and help' do
        expect { cli.start 'unknown' }
          .to raise_error(SystemExit)
          .and output(/Unknown command: unknown/)
          .to_stdout
      end
    end

    context 'with ComicBook::Error' do
      before do
        allow(ComicBook).to receive(:extract).and_raise ComicBook::Error, 'Test error'
        allow(File).to receive(:exist?).and_return true
      end

      it 'shows error message and exits' do
        expect { cli.start ['extract', 'test.cbz'] }
          .to raise_error(SystemExit)
          .and output(/Error: Test error/)
          .to_stdout
      end
    end
  end

  describe 'extract command' do
    before do
      load_fixture('cbz/simple.cbz').copy_to cbz_file
    end

    context 'with valid file' do
      before do
        allow(ComicBook).to receive(:extract).with cbz_file, {}
      end

      it 'extracts cbz file' do
        expect { cli.start ['extract', cbz_file] }
          .to output(/Extracted #{Regexp.escape(cbz_file)}/)
          .to_stdout

        expect(ComicBook).to have_received(:extract).with cbz_file, {}
      end

      context 'with --to option' do
        let(:to_path) { File.join(temp_dir, 'output') }

        before do
          allow(ComicBook).to receive(:extract).with cbz_file, { to: to_path }
        end

        it 'extracts file' do
          expect { cli.start ['extract', cbz_file, '--to', to_path] }
            .to output(/Extracted.*to #{Regexp.escape(to_path)}/)
            .to_stdout

          expect(ComicBook).to have_received(:extract).with cbz_file, { to: to_path }
        end
      end

      context 'with --from option' do
        it 'extracts file' do
          expect { cli.start ['extract', '--from', cbz_file] }
            .to output(/Extracted #{Regexp.escape(cbz_file)}/)
            .to_stdout

          expect(ComicBook).to have_received(:extract).with cbz_file, {}
        end
      end

      context 'with --images-only option' do
        before do
          allow(ComicBook).to receive(:extract).with cbz_file, { images_only: true }
        end

        it 'extracts only image files' do
          expect { cli.start ['extract', cbz_file, '--images-only'] }
            .to output(/Extracted #{Regexp.escape(cbz_file)}/)
            .to_stdout

          expect(ComicBook).to have_received(:extract).with cbz_file, { images_only: true }
        end
      end

      context 'with --delete-original option' do
        before do
          allow(ComicBook).to receive(:extract).with cbz_file, { delete_original: true }
        end

        it 'deletes source archive after extraction' do
          expect { cli.start ['extract', cbz_file, '--delete-original'] }
            .to output(/Extracted #{Regexp.escape(cbz_file)}/)
            .to_stdout

          expect(ComicBook).to have_received(:extract).with cbz_file, { delete_original: true }
        end
      end
    end

    context 'with EPUB file' do
      let(:epub_file) { File.join temp_dir, 'test.epub' }

      before do
        load_fixture('epub/fixed_layout.epub').copy_to epub_file
      end

      it 'extracts the pages of an epub file' do
        expect { cli.start ['extract', epub_file] }
          .to output(/Extracted #{Regexp.escape(epub_file)}/)
          .to_stdout

        expect(File).to exist File.join(temp_dir, 'test.cb', 'page_001.jpg')
      end
    end

    context 'with PDF file' do
      let(:pdf_file) { File.join temp_dir, 'test.pdf' }

      before do
        load_fixture('pdf/simple.pdf').copy_to pdf_file
        allow(ComicBook).to receive(:extract).with pdf_file, {}
      end

      it 'extracts pdf file' do
        expect { cli.start ['extract', pdf_file] }
          .to output(/Extracted #{Regexp.escape(pdf_file)}/)
          .to_stdout

        expect(ComicBook).to have_received(:extract).with pdf_file, {}
      end

      context 'with --dpi option' do
        before do
          allow(ComicBook).to receive(:extract).with pdf_file, { dpi: 600 }
        end

        it 'passes dpi to extract' do
          expect { cli.start ['extract', pdf_file, '--dpi', '600'] }
            .to output(/Extracted #{Regexp.escape(pdf_file)}/)
            .to_stdout

          expect(ComicBook).to have_received(:extract).with pdf_file, { dpi: 600 }
        end
      end
    end

    context 'with missing source file' do
      it 'shows error for nonexistent file' do
        expect { cli.start ['extract', 'nonexistent.cbz'] }
          .to raise_error(SystemExit)
          .and output(/Error: Source file not found/)
          .to_stdout
      end

      it 'shows error for no source file' do
        expect { cli.start 'extract' }
          .to raise_error(SystemExit)
          .and output(/Error: Source file required/)
          .to_stdout
      end
    end

    context 'with existing destination' do
      let(:existing_path) { File.join temp_dir, 'existing' }

      before do
        FileUtils.touch existing_path
      end

      it 'shows error when destination exists' do
        expect { cli.start ['extract', cbz_file, '--to', existing_path] }
          .to raise_error(SystemExit)
          .and output(/Error: Destination already exists/)
          .to_stdout
      end
    end

    context 'with unsupported formats' do
      context 'with CBA files' do
        let(:cba_file) { File.join temp_dir, 'test.cba' }

        before do
          FileUtils.touch cba_file
        end

        it 'shows error' do
          expect { cli.start ['extract', cba_file] }
            .to raise_error(SystemExit)
            .and output(/Error: Unsupported format: .cba/)
            .to_stdout
        end
      end
    end
  end

  describe 'archive command' do
    before do
      FileUtils.mkdir_p test_folder
      FileUtils.touch File.join(test_folder, 'page1.jpg')
    end

    context 'with valid folder' do
      let(:comic_book) { instance_double ComicBook }

      before do
        allow(ComicBook).to receive(:new).with(test_folder).and_return comic_book
        allow(comic_book).to receive(:archive).with({})
      end

      it 'archives folder' do
        expect { cli.start ['archive', test_folder] }
          .to output(/Archived #{Regexp.escape(test_folder)}/)
          .to_stdout
      end

      context 'with --to option' do
        let(:to_path) { File.join(temp_dir, 'output.cbz') }

        before do
          allow(ComicBook).to receive(:new).with(test_folder).and_return comic_book
          allow(comic_book).to receive(:archive).with({ to: to_path })
        end

        it 'archives folder to specified path' do
          expect { cli.start ['archive', test_folder, '--to', to_path] }
            .to output(/Archived.*to #{Regexp.escape(to_path)}/)
            .to_stdout
        end
      end

      context 'with --from option' do
        before do
          allow(ComicBook).to receive(:new).with(test_folder).and_return comic_book
          allow(comic_book).to receive(:archive).with({})
        end

        it 'archives folder with --from option' do
          expect { cli.start ['archive', '--from', test_folder] }
            .to output(/Archived #{Regexp.escape(test_folder)}/)
            .to_stdout
        end
      end

      context 'with --delete-original option' do
        before do
          allow(ComicBook).to receive(:new).with(test_folder).and_return comic_book
          allow(comic_book).to receive(:archive).with({ delete_original: true })
        end

        it 'deletes source folder after archiving' do
          expect { cli.start ['archive', test_folder, '--delete-original'] }
            .to output(/Archived #{Regexp.escape(test_folder)}/)
            .to_stdout

          expect(comic_book).to have_received(:archive).with({ delete_original: true })
        end
      end
    end

    context 'with missing source folder' do
      it 'shows error for nonexistent folder' do
        expect { cli.start %w[archive nonexistent] }
          .to raise_error(SystemExit)
          .and output(/Error: Source folder not found/)
          .to_stdout
      end

      it 'shows error for no source folder' do
        expect { cli.start 'archive' }
          .to raise_error(SystemExit)
          .and output(/Error: Source folder required/)
          .to_stdout
      end

      context 'when source is not a directory' do
        let(:file_path) { File.join temp_dir, 'notdir.txt' }

        before do
          FileUtils.touch file_path
        end

        it 'shows error' do
          expect { cli.start ['archive', file_path] }
            .to raise_error(SystemExit)
            .and output(/Error: Source must be a directory/)
            .to_stdout
        end
      end
    end

    context 'with existing destination' do
      let(:existing_path) { File.join temp_dir, 'existing.cbz' }

      before do
        FileUtils.touch existing_path
      end

      it 'shows error when destination exists' do
        expect { cli.start ['archive', test_folder, '--to', existing_path] }
          .to raise_error(SystemExit)
          .and output(/Error: Destination already exists/)
          .to_stdout
      end
    end

    context 'with unsupported output formats' do
      context 'with CBR output' do
        let(:cbr_path) { File.join temp_dir, 'output.cbr' }

        it 'shows error explaining RAR is proprietary' do
          expect { cli.start ['archive', test_folder, '--to', cbr_path] }
            .to raise_error(SystemExit)
            .and output(/Error: Cannot archive to CBR format \(RAR is proprietary\)/)
            .to_stdout
        end
      end

      context 'with CBA output' do
        let(:cba_path) { File.join temp_dir, 'output.cba' }

        it 'shows error explaining ACE is not supported' do
          expect { cli.start ['archive', test_folder, '--to', cba_path] }
            .to raise_error(SystemExit)
            .and output(/Error: Cannot archive to CBA format \(ACE is not supported\)/)
            .to_stdout
        end
      end

      context 'with unknown format' do
        let(:unknown_path) { File.join temp_dir, 'output.xyz' }

        it 'shows unsupported format error' do
          expect { cli.start ['archive', test_folder, '--to', unknown_path] }
            .to raise_error(SystemExit)
            .and output(/Error: Unsupported archive format: .xyz/)
            .to_stdout
        end
      end
    end
  end

  describe 'info command' do
    let(:info_cbz) { File.join temp_dir, 'with_comicinfo.cbz' }

    before do
      load_fixture('cbz/with_comicinfo.cbz').copy_to info_cbz
    end

    context 'with default verbose format' do
      it 'shows comic info' do
        expect { cli.start ['info', info_cbz] }
          .to output(/title.*The Amazing Spider-Man/m)
          .to_stdout
      end
    end

    context 'with --format terse' do
      it 'shows single line output' do
        expect { cli.start ['info', info_cbz, '--format', 'terse'] }
          .to output(/title=The Amazing Spider-Man/)
          .to_stdout
      end
    end

    context 'with --format json' do
      it 'shows JSON output' do
        expect { cli.start ['info', info_cbz, '--format', 'json'] }
          .to output(/"title":"The Amazing Spider-Man"/)
          .to_stdout
      end
    end

    context 'with --format yaml' do
      it 'shows YAML output' do
        expect { cli.start ['info', info_cbz, '--format', 'yaml'] }
          .to output(/title: The Amazing Spider-Man/)
          .to_stdout
      end
    end

    context 'with --only filter' do
      it 'shows only specified fields' do
        expect { cli.start ['info', info_cbz, '--only', 'title,publisher'] }
          .to output(/title.*The Amazing Spider-Man.*publisher.*Marvel Comics/m)
          .to_stdout
      end
    end

    context 'with --except filter' do
      it 'excludes specified fields' do
        expect { cli.start ['info', info_cbz, '--except', 'title'] }
          .to output(/publisher.*Marvel Comics/m)
          .to_stdout

        expect { cli.start ['info', info_cbz, '--except', 'title'] }
          .not_to output(/^title\s/)
          .to_stdout
      end
    end

    context 'with --from option' do
      it 'reads from specified path' do
        expect { cli.start ['info', '--from', info_cbz] }
          .to output(/title.*The Amazing Spider-Man/m)
          .to_stdout
      end
    end

    context 'with invalid format' do
      it 'shows error' do
        expect { cli.start ['info', info_cbz, '--format', 'invalid'] }
          .to raise_error(SystemExit)
          .and output(/Error: Invalid format: invalid/)
          .to_stdout
      end
    end

    context 'with missing source file' do
      it 'shows error' do
        expect { cli.start ['info', 'nonexistent.cbz'] }
          .to raise_error(SystemExit)
          .and output(/Error: Source file not found/)
          .to_stdout
      end

      it 'shows error for no source file' do
        expect { cli.start 'info' }
          .to raise_error(SystemExit)
          .and output(/Error: Source file required/)
          .to_stdout
      end
    end

    context 'with archive without ComicInfo.xml' do
      let(:no_info_cbz) { File.join temp_dir, 'simple.cbz' }

      before do
        load_fixture('cbz/simple.cbz').copy_to no_info_cbz
      end

      it 'shows error' do
        expect { cli.start ['info', no_info_cbz] }
          .to raise_error(SystemExit)
          .and output(/Error: No ComicInfo.xml found/)
          .to_stdout
      end
    end
  end
end
