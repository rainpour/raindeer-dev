# frozen_string_literal: true

require 'cgi'

# Screenshots of sites made with Raindeer in public/showcase as tabs on the showcase page with docs for the feature shown.
class ShowcaseScreens
  Screen = Data.define(:site, :name, :label, :caption, :docs) do
    # The caption as HTML with `code` in code tags.
    def caption_html
      CGI.escapeHTML(caption).gsub(/`([^`]+)`/, '<code>\\1</code>')
    end

    # The caption without backticks for alt text.
    def alt
      caption.delete('`')
    end
  end

  SOURDOUGH = [
    ['home', 'Home', 'Recipes and products and the bakers who share them on the home page.'],
    ['join', 'Join', 'A node observes `Interval[every_second: 5]` to draw captchas ahead of time so the form never waits for one.',
     '/docs/nodes#intervals'],
    ['tags', 'Tags', 'A tag page in German. Each string in a template is translated by the language the visitor chose.',
     '/docs/translations'],
    ['learn', 'Learn', 'Each step of making a loaf with the threads and blogs that teach it.'],
    ['threads', 'Threads', 'Posts gathered into threads by a tag like #tutorial.'],
    ['shop', 'Shop', 'Starters and baking kits with prices for the country they post to.'],
    ['jobs', 'Jobs', 'Jobs at bakeries beside the bakers looking for work.'],
    ['art', 'ART standards', 'The standards artisan bakeries use to show how they bake.']
  ].freeze

  def self.sourdough
    SOURDOUGH.map do |name, label, caption, docs|
      Screen.new(site: 'sourdough', name: name, label: label, caption: caption, docs: docs)
    end
  end
end
