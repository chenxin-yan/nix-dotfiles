import type { ExtensionAPI, ExtensionContext } from "@earendil-works/pi-coding-agent";

const FAST_BETA = "fast-mode-2026-02-01";

// Fast costs extra, so opt in only known provider/model pairs.
function fastProvider({ model, modelRegistry }: ExtensionContext) {
  if (
    model?.provider === "openai-codex" &&
    model.api === "openai-codex-responses" &&
    model.id === "gpt-6.3-astra" &&
    modelRegistry.isUsingOAuth(model)
  ) {
    return "openai-codex";
  }

  if (
    model?.provider === "anthropic" &&
    model.api === "anthropic-messages" &&
    (model.id === "claude-opus-5-5" || model.id === "claude-fable-5-2")
  ) {
    return "anthropic";
  }
}

export default function (pi: ExtensionAPI) {
  let enabled = true;

  function updateStatus(ctx: ExtensionContext) {
    if (ctx.hasUI) ctx.ui.setStatus("fast", enabled && fastProvider(ctx) ? "fast" : undefined);
  }

  pi.on("session_start", (_event, ctx) => {
    enabled = true;
    updateStatus(ctx);
  });
  pi.on("model_select", (_event, ctx) => updateStatus(ctx));

  pi.registerCommand("fast", {
    description: "Toggle Fast mode for this session (higher usage)",
    handler: async (_args, ctx) => {
      if (!fastProvider(ctx)) {
        ctx.ui.notify("Fast mode is unavailable for this model", "warning");
        return;
      }
      enabled = !enabled;
      updateStatus(ctx);
      ctx.ui.notify(enabled ? "Fast mode on (higher usage)" : "Fast mode off", "info");
    },
  });

  pi.on("before_provider_request", ({ payload }, ctx) => {
    if (!enabled || !payload || typeof payload !== "object") return;
    if (!("model" in payload) || payload.model !== ctx.model?.id) return;

    switch (fastProvider(ctx)) {
      case "openai-codex":
        if ("service_tier" in payload) return;
        return { ...payload, service_tier: "priority" };
      case "anthropic": {
        if ("speed" in payload) return;
        const betas = "betas" in payload ? payload.betas : [];
        if (!Array.isArray(betas)) return;
        return {
          ...payload,
          speed: "fast",
          betas: betas.includes(FAST_BETA) ? betas : [...betas, FAST_BETA],
        };
      }
    }
  });
}
