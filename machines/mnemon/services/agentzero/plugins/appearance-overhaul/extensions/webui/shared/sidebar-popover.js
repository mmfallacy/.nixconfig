// Place row actions beside the sidebar when possible, or above/below on mobile.
export function placeMenu(trigger, menu) {
  const anchor = trigger.getBoundingClientRect();
  const panel = trigger.closest("#left-panel").getBoundingClientRect();
  const margin = 12;
  const gap = 8;
  const maxLeft = innerWidth - menu.offsetWidth - margin;
  const maxTop = innerHeight - menu.offsetHeight - margin;
  const beside = panel.right + gap <= maxLeft && innerWidth > 768;
  const left = beside ? panel.right + gap : anchor.right - menu.offsetWidth;
  let top = anchor.top;
  if (!beside) {
    top = anchor.bottom + gap <= maxTop
      ? anchor.bottom + gap
      : anchor.top - menu.offsetHeight - gap;
  }
  menu.style.left = `${Math.max(margin, Math.min(left, maxLeft))}px`;
  menu.style.top = `${Math.max(margin, Math.min(top, maxTop))}px`;
}
