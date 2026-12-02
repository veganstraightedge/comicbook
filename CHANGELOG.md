## [Unreleased]

### Added

- `ComicBook#page_count`: how many pages a comic has, read from the archive's list of members without extracting anything (for a PDF, from its page count)
- `ComicBook#page_data(page)`: the image data of one page, as a binary String, read without extracting the rest of the comic. A CBZ decompresses only that member; a CB7 or CBT extracts only that member into memory; a CBR has `unar` extract only that member (in a solid 7-Zip or RAR, the members before it are decompressed on the way); a PDF page is rendered to a JPEG at 300 DPI. Each adapter answers `#read(entry_path)`, and `CLIHelpers.unar_extract` takes `only:`
- `ComicBook#cover_page` and `#cover_data`: the cover page and its image data, read without extracting the comic. The cover is the page `ComicInfo.xml` marks `FrontCover`, if any, and otherwise the first page
- `ComicBook#cover_thumbnail(longest_side:)`: the cover as a JPEG scaled down so its longest side is at most `longest_side` pixels (`ComicBook::DEFAULT_THUMBNAIL_LONGEST_SIDE`, 600, by default). A smaller cover keeps its size. Made by the new `ComicBook::Thumbnail` with libvips, through the `ruby-vips` dependency PDF support already has
- EPUB, read-only: `ComicBook.load 'Issue1.epub'` has `type == :epub`. The pages are the images in reading order: those the spine's pages show (an `<img>`, or an SVG `<image>`, as fixed-layout comic EPUBs do), or every image in the manifest, in manifest order, when they show none. The cover is the package document's `cover-image` (EPUB 3) or `<meta name="cover">` (EPUB 2), unless `ComicInfo.xml` marks a `FrontCover`; a cover not among the pages comes first. `pages`, `page_count`, `page_data`, `cover_page`, `cover_data`, `cover_thumbnail`, `files` and `info` work as they do for a CBZ. An EPUB is told from its first member, `mimetype`, so one named `.cbz` opens as an EPUB. `ComicBook::EPUB::Package` reads the package document with Nokogiri, now a direct dependency
- Extracting an EPUB writes only its pages, in reading order, as `page_001.jpg`, `page_002.png`, ... (`ComicBook::EPUB::Extractor`), so archiving the folder converts it to a `.cbz` with the pages in order
- `comicbook extract` and `comicbook info` take `.epub` files

### Changed

- `ComicBook#info` on a CBR extracts only `ComicInfo.xml` instead of the whole archive. Every format now reads `ComicInfo.xml` without extracting the pages

## [0.5.0] - 2026-11-19

### Added

- `ComicBook#arrange_pages(sources, template:)`: make a folder's page images exactly the given files, in order. Reorders, deletes, and adds pages of an extracted comic in one step: pages stay in the subfolder they were in, files that are not images are left alone, and a `ComicInfo.xml` in the folder has its `<Page>` entries and `PageCount` updated to match. Pages are named `page_001…` unless a `template:` such as `{series}_{number:3}_{page:4}` is given, which the comicinfo gem's `Issue#page_filename` fills in from the folder's `ComicInfo.xml`. `ComicBook::PageArranger` does the work
- Format support is public: `ComicBook::TYPES`, `ComicBook::READABLE_TYPES` (everything but `:cba`) and `ComicBook::WRITABLE_TYPES` (`:cb`, `:cb7`, `:cbt`, `:cbz`)
- `ComicBook::DEFAULT_PAGE_FILENAME_TEMPLATE` (`page_{page:3}`)

### Fixed

- Mislabelled archives now open. A comic's type is told from the bytes the file starts with, so a RAR named `.cbz` (common in the wild) loads with `type == :cbr` and is read as one. ZIP, RAR, 7-Zip, TAR, PDF and ACE are recognized, by the new `ComicBook::Signature`. The extension still decides which files are comics at all (a `.zip` is refused as before) and is used when the contents are not recognized
- macOS metadata is no longer part of a comic. Archives made on a Mac can carry AppleDouble members (`._page1.jpg`, written by `tar` beside a file with extended attributes) or a `__MACOSX` folder (where Finder's Compress puts the same data). They were listed as files, counted as pages because their names end in an image extension, and extracted. All formats now leave them out of `files`, `pages` and `extract`, and a folder's `__MACOSX` is left out when it is archived. `ComicBook::Entry#macos_metadata?` is the check

### Changed

- Requires comicinfo 2.1 or later (was 2.0)
- CI runs on `ubuntu-24.04` instead of `ubuntu-latest`: on Ubuntu 26.04 the `seven-zip` gem crashed Ruby when reading an empty 7z
- CI retries a stalled package download instead of hanging, and installs from Ubuntu's main archive: installing `unar` and `libvips-dev` was stalling on the runner's regional mirror
- Bump Ruby version from 4.0.5 to 4.0.9 (`.ruby-version`, `required_ruby_version`, CI matrix)
- Brought `README.md`, `SYSTEM.md`, `AGENT.md` and `TODO.md` up to date: CBR, PDF, `.cb` folders, the CLI, `files`, and `contents:` are documented as they work today; finished roadmap items are removed

## [0.4.0] - 2026-06-18

### Added

- `contents:` option when archiving a folder — choose what goes into the archive: `:all` (default, every file), `:images` (images only), or `:images_and_info` (images plus `ComicInfo.xml` / `MetronInfo.xml`). Lets a comic be repackaged without dropping its metadata sidecars
- `ComicBook#files(type:)` — list a comic's files, filtered the same three ways, as `ComicBook::Entry` objects that answer `#image?` and `#info?`

### Changed

- Pages are now ordered by full entry path; archives previously ordered by basename (affects nested archives only)
- Bump Ruby version from 4.0.2 to 4.0.5 (`.ruby-version`, `required_ruby_version`, CI matrix)

## [0.3.0] - 2026-04-14

### Added

- PDF to comic book conversion (PDF → .cb → .cbz/.cb7/.cbt) with configurable DPI (default 300)
- PDF adapter with extract and pages support using libvips
- `ruby-vips` gem dependency (lazy-loaded, only required for PDF features)
- `ComicBook#info` method to read ComicInfo.xml metadata from archives and folders
- `comicinfo` gem dependency for ComicInfo.xml parsing
- `ComicBook::Info` alias for `ComicInfo::Issue`
- `comicbook info` CLI subcommand with `--format` (verbose, terse, json, yaml), `--only`, and `--except` options
- `--dpi` CLI option for PDF extraction
- `--version`/`-v` CLI flag
- Install `libvips-dev` in CI workflow

## [0.2.0] - 2025-11-17

### Added

- CBR extraction support using vendored `unar`/`lsar` binaries
- `--delete-original` CLI option for both extract and archive commands
- `--images-only` CLI option for extract command
- `images_only` option for Ruby API extraction
- `delete_original` option for Ruby API extraction and archiving
- CLI validation for unsupported archive output formats (CBR, CBA)

## [0.1.0] - 2025-10-26

### Added

- Initial release
- CBZ support (extract and archive)
- CB7 support (extract and archive)
- CBT support (extract and archive)
- CLI tool with `extract` and `archive` commands
- Ruby API with `ComicBook.extract`, `ComicBook.new().archive`, and `ComicBook.new().pages`
