import { store as preferences } from "/components/sidebar/bottom/preferences/preferences-store.js";
import { isGroupComplete } from "/components/messages/process-group/process-group-dom.js";

// drawMessageAgent builds GEN details from these fields, not the log text.
// Collapsed steps have only an action row until native deferred rendering runs.
function hasValue(value) {
  if (Array.isArray(value)) return value.some(hasValue);
  if (value && typeof value === "object") return Object.values(value).some(hasValue);
  return value != null && String(value).trim() !== "";
}

const reserved = new Set([
  "thoughts", "step", "reasoning", "tool_name", "tool_args", "args", "headline",
]);

function hasAgentDetail(kvps, showToolArgs) {
  if (hasValue(kvps?.thoughts) || hasValue(kvps?.step)) return true;
  if (!showToolArgs || kvps?.tool_name === "response") return false;
  if (hasValue(kvps?.tool_name)) return true;
  return Object.entries(kvps?.tool_args ?? kvps?.args ?? {}).some(
    ([key, value]) => !reserved.has(key) && hasValue(value),
  );
}

export default function updateProcessSteps({ history, results }) {
  for (const { args, result } of results) {
    const step = result?.step;
    if (!step) continue;
    const empty = args.type === "agent" && step.dataset.stepCode === "GEN"
      && !hasAgentDetail(args.kvps, preferences.showToolArgs);
    step.toggleAttribute("data-empty-gen", empty);
    if (empty && step.classList.contains("expanded")) step.__setExpanded(false);
  }

  // Apply defaults before the native window renderer restores manual choices.
  for (const group of history.querySelectorAll(".process-group:not([data-disclosure-set])")) {
    if (!isGroupComplete(group)) continue;
    group.setAttribute("data-disclosure-set", "");
    if (group.classList.contains("expanded")) group.__setExpanded(false);
  }
}
