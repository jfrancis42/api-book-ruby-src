# frozen_string_literal: true

require "faraday"
require "nokogiri"
require "time"

module GitHub
  class FeedClient
    def initialize
      @conn = Faraday.new do |f|
        f.headers["User-Agent"] = "ruby-on-the-wire/1.0"
      end
    end

    def commits(owner, repo, branch: "master")
      url = "https://github.com/#{owner}/#{repo}" \
            "/commits/#{branch}.atom"
      resp = @conn.get(url)
      parse_feed(resp.body)
    end

    def releases(owner, repo)
      url = "https://github.com/#{owner}/#{repo}" \
            "/releases.atom"
      resp = @conn.get(url)
      parse_feed(resp.body)
    end

    def tags(owner, repo)
      url = "https://github.com/#{owner}/#{repo}/tags.atom"
      resp = @conn.get(url)
      doc  = Nokogiri::XML(resp.body)
      doc.remove_namespaces!

      doc.css("entry").map do |entry|
        {
          name: entry.css("title").text.strip,
          sha:  entry.css("id").text,
          url:  entry.css("link").first&.[]("href")
        }
      end
    end

    def parse_feed(xml_string,
                   title_selector: "title",
                   url_selector:   "link")
      doc = Nokogiri::XML(xml_string)
      doc.remove_namespaces!

      doc.css("entry").map do |entry|
        {
          title:   entry.css(title_selector).text.strip,
          url:     entry.css(url_selector).first&.[]("href"),
          author:  entry.css("author name").text,
          updated: begin
            Time.parse(entry.css("updated").text)
          rescue ArgumentError
            nil
          end
        }
      end
    end
  end
end
