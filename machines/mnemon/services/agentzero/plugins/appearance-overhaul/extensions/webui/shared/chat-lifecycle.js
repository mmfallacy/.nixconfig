// Bind to the live history, never the temporary window used for replay.
export function defineChatComponent(name, bind, controlSelector) {
  if (customElements.get(name)) return;

  class ChatComponent extends HTMLElement {
    connectedCallback() {
      this.lifecycle = new MutationObserver(() => this.attachChat());
      this.attachChat();
    }

    attachChat() {
      const wrapper = document.getElementById("chat-area-wrapper");
      const history = wrapper?.querySelector("#chat-history:not(.message-window-staging)");
      const control = controlSelector ? wrapper?.querySelector(controlSelector) : null;
      if (this.binding && history === this.history && control === this.control) return;
      this.binding?.abort();
      this.lifecycle.disconnect();

      // Watch replacements along the owner path, not all streaming descendants.
      for (let node = control?.parentElement ?? wrapper ?? document.body; node; node = node.parentElement) {
        this.lifecycle.observe(node, { childList: true });
      }
      this.history = history;
      this.control = control;
      this.binding = new AbortController();
      if (history && (!controlSelector || control)) {
        bind({ history, control, signal: this.binding.signal });
      }
    }

    disconnectedCallback() {
      this.lifecycle.disconnect();
      this.binding.abort();
      this.binding = null;
    }
  }

  customElements.define(name, ChatComponent);
}
