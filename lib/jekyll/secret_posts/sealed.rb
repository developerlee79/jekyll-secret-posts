# frozen_string_literal: true

module Jekyll
  module SecretPosts
    module Sealed
      attr_writer :secret_url

      def self.apply(doc, tokenizer)
        warn_about_ignored_permalink(doc) if doc.data["permalink"]
        permalink = tokenizer.url_for(doc.collection.label, doc.relative_path)
        url = Jekyll::URL.new(placeholders: {}, permalink: permalink).to_s
        doc.data["permalink"] = url
        doc.data["sitemap"] = false
        doc.extend(self)
        doc.secret_url = url
      end

      def self.warn_about_ignored_permalink(doc)
        Jekyll.logger.warn "Secret posts: ignoring permalink #{doc.data['permalink'].inspect} on " \
                           "#{doc.relative_path}; secret posts are published only at their hashed URL."
      end

      def url
        @secret_url
      end

      def next_doc
        nil
      end

      def previous_doc
        nil
      end
    end
  end
end
