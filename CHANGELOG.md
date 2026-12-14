# Changelog

All notable changes to this project are documented here.

The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [0.2.0]

Security release. Secret URLs are unchanged for secret posts that did not set a
`permalink`, so links already shared for them keep working. Posts that did are
now served only at their hashed URL, and links to the old path stop working.

### Fixed

- A `permalink` in a secret post's front matter, or one applied to every
  document through `defaults` in `_config.yml`, replaced the hashed URL, so the
  post was published at a guessable path. The hashed URL is now assigned after
  Jekyll has read front matter and defaults, ahead of other plugins' read hooks,
  and stays the document's URL even if another plugin reads or rewrites it
  earlier or adds the document later. An ignored `permalink` is named in a build
  warning. `sitemap: true` on a secret post is overridden the same way.
- `page.next` and `page.previous` on a secret post pointed at other secret
  posts, so a layout with previous/next links let anyone holding one link walk
  to the rest. Both are now empty on secret posts.

### Changed

- `jekyll build` stops with an error when `JEKYLL_SECRET_SALT` is unset or
  blank, instead of publishing guessable URLs with only a warning. `jekyll serve`
  still builds and warns, for local preview.
- The gem requires MFA for publishing (`rubygems_mfa_required`).

### Added

- `Jekyll::SecretPosts::VERSION`.
- Documentation of repository and deploy-branch visibility, and of analytics or
  comment widgets on secret pages, as exposures the plugin cannot prevent.
- Ruby 3.4 in the CI matrix. CI actions are pinned to commit SHAs.

## [0.1.1]

Security release. Secret URLs are unchanged: the token derivation is untouched
and is now pinned by tests, so links already shared keep working.

### Fixed

- Files in the secret directory without YAML front matter were published
  unhashed. Jekyll reads them as static files, which never reach the tokenizer
  or the meta injection, so they were served verbatim at the collection default
  `/<collection_name>/<path>` — no token, no `noindex`. This affected
  attachments placed next to a secret post, and posts whose front matter block
  was missing. Such files are now dropped from the build and named in a warning.
- `source_dir` un-excluded a directory Jekyll serves as ordinary content. The
  key never moved anything, but it was what got stripped from `exclude`, so a
  value without a leading underscore re-published a directory the site had
  excluded on purpose. The source directory is now derived from
  `collection_name`, and only that underscored path is ever un-excluded.
- The `noindex` meta was injected by matching a literal `<head>`, so a theme
  opening the head with attributes fell through to prepending ahead of the
  doctype — quirks mode, and a robots meta outside `<head>` that crawlers
  ignore.
- The redirect page at `url_prefix` carried no `noindex` and stayed indexable.
- `redirect_url` and `baseurl` reached the redirect page unvalidated. Only
  `http(s)://` URLs and root-relative paths are accepted now; anything else
  warns and falls back to `/`.
- `list_urls` treated any non-blank value as true, so a quoted `"false"`
  switched secret URL logging on. It now requires a YAML boolean.

### Added

- `<meta name="referrer" content="no-referrer">` on every secret page, so the
  secret URL is not handed to third parties in the `Referer` header of outbound
  links, images, and scripts.
- A build warning when `JEKYLL_SECRET_SALT` is unset or shorter than 16
  characters. Without a salt the hashed input is only the collection name and
  the file path, both usually public in the site repository.
- A build warning when a configured `source_dir` disagrees with the directory
  Jekyll reads, and when the plugin takes over a collection the site already
  declared.
- Documentation of what the plugin does and does not protect, including that
  templates iterating `site.documents` will publish every secret URL into a
  search index.
- Continuous integration running the test suite across supported Ruby versions,
  the linter, and a gem build.

### Changed

- `source_dir` is derived from `collection_name` rather than read from the
  configuration. Setting it to a directory that does not match is ignored with
  a warning.

## [0.1.0]

Initial release.
