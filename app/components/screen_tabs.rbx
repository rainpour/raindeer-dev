# frozen_string_literal: true

# Screenshots of a site chosen by tabs and shown one after the other without JavaScript.
class ScreenTabs < LowNode
  def render(event:, title:, screens:)
    <div class="screen-tabs">
      <div class="tabs" role="tablist" aria-label="{title} screens">
        <{ for: screen in: screens }>
          <button type="button" role="tab" id="tab-{screen.site}-{screen.name}" aria-controls="screen-{screen.site}-{screen.name}">{screen.label}</button>
        <{ :for }>
      </div>

      <{ for: screen in: screens }>
        <figure class="screen" role="tabpanel" id="screen-{screen.site}-{screen.name}" aria-labelledby="tab-{screen.site}-{screen.name}">
          <img src="/showcase/{screen.site}/{screen.name}.png" width="1280" height="800" loading="lazy" alt="{title}: {screen.alt}">
          <figcaption>
            <{ screen.caption_html }>
            <{ if: screen.docs }>
              <a href="{screen.docs}">{"How it works"}</a>
            <{ :if }>
          </figcaption>
        </figure>
      <{ :for }>
    </div>
  end
end
