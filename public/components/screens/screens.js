// Shows one screenshot at a time by a tab's click or the arrow keys and starts with the first.
document.querySelectorAll('.screen-tabs').forEach((tabs) => {
  const buttons = [...tabs.querySelectorAll('[role="tab"]')];
  const panels = [...tabs.querySelectorAll('[role="tabpanel"]')];

  const choose = (chosen) => {
    buttons.forEach((button, index) => {
      const selected = button === chosen;
      button.setAttribute('aria-selected', selected);
      button.tabIndex = selected ? 0 : -1;
      panels[index].hidden = !selected;
    });
  };

  buttons.forEach((button, index) => {
    button.addEventListener('click', () => choose(button));
    button.addEventListener('keydown', (event) => {
      const step = { ArrowRight: 1, ArrowLeft: -1 }[event.key];
      if (!step) return;

      const next = buttons[(index + step + buttons.length) % buttons.length];
      choose(next);
      next.focus();
    });
  });

  choose(buttons[0]);
});
