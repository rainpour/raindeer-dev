# frozen_string_literal: true

class ShowcaseNode < LowNode
  observe '/showcase'

  def initialize(event:)
    @title = 'Showcase'
    @sourdough = ShowcaseScreens.sourdough
  end

  def render(event:)
    <{ Layout: title=@title section='section-showcase' path='/showcase' }>
      <div class="page-intro">
        <h1>{"Showcase"}</h1>
        <p>{"Sites made with Raindeer."}</p>
      </div>

      <section class="showcase">
        <h2><a href="https://sourdough.com.au">{"Sourdough.com"}</a></h2>
        <p class="lead">{"A community of bakers since 2005."}</p>

        <{ ScreenTabs title='Sourdough.com' screens=@sourdough }>
      </section>
    <{ :Layout }>
  end
end
