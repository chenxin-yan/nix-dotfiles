import { calculateCost } from "@earendil-works/pi-ai/models";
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
  // TODO: Remove this accounting when Pi persists post-hook tiers and prices them
  // (https://github.com/earendil-works/pi/issues/12308).
  let request: {
    model: string;
    requested: "priority" | "fast";
    reported?: "priority" | "fast" | "standard" | "flex" | "default";
  } | undefined;

  function updateStatus(ctx: ExtensionContext) {
    if (ctx.hasUI) ctx.ui.setStatus("fast", enabled && fastProvider(ctx) ? "fast" : undefined);
  }

  pi.on("session_start", (_event, ctx) => {
    enabled = true;
    request = undefined;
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
    request = undefined;
    if (!enabled || !payload || typeof payload !== "object") return;
    if (!ctx.model || !("model" in payload) || payload.model !== ctx.model.id) return;

    switch (fastProvider(ctx)) {
      case "openai-codex":
        if ("service_tier" in payload) return;
        request = { model: ctx.model.id, requested: "priority" };
        return { ...payload, service_tier: request.requested };
      case "anthropic": {
        if ("speed" in payload) return;
        const betas = "betas" in payload ? payload.betas : [];
        if (!Array.isArray(betas)) return;
        request = { model: ctx.model.id, requested: "fast" };
        return {
          ...payload,
          speed: request.requested,
          betas: betas.includes(FAST_BETA) ? betas : [...betas, FAST_BETA],
        };
      }
    }
  });

  pi.on("provider_stream_event", ({ data, model }) => {
    if (!request || model !== request.model || !data || typeof data !== "object" || !("type" in data)) return;
    if (request.requested === "fast" && data.type === "message_start" && "message" in data) {
      const message = data.message;
      if (!message || typeof message !== "object" || !("usage" in message)) return;
      const usage = message.usage;
      if (!usage || typeof usage !== "object" || !("speed" in usage)) return;
      if (usage.speed === "fast" || usage.speed === "standard") request.reported = usage.speed;
    } else if (request.requested === "priority" && "response" in data &&
      (data.type === "response.completed" || data.type === "response.done" || data.type === "response.incomplete")) {
      const response = data.response;
      if (!response || typeof response !== "object" || !("service_tier" in response)) return;
      const tier = response.service_tier;
      if (tier === "priority" || tier === "fast" || tier === "flex" || tier === "default") request.reported = tier;
    }
  });

  pi.on("message_end", ({ message }, ctx) => {
    if (message.role !== "assistant" || !request) return;
    const { model, requested, reported } = request;
    request = undefined;
    if (message.model !== model || ctx.model?.id !== model || message.provider !== ctx.model.provider) return;
    if ("serviceTier" in message.usage) return;

    // Codex can echo "default" for a priority request. Keep the echo separate from the estimate.
    const serviceTier = !reported || reported === "default" ? requested : reported;
    const usage = {
      ...message.usage,
      requestedServiceTier: requested,
      reportedServiceTier: reported,
      serviceTier,
    };
    const cost = usage.cost;
    if ((serviceTier === "fast" || serviceTier === "priority") && !cost.totalFromProvider &&
      (!message.responseModel || message.responseModel === model) && cost.total > 0) {
      // Pi already prices some priority responses. Only adjust an exact catalog-rate match.
      const base = calculateCost(ctx.model, { ...usage, cost: { ...cost } });
      if (cost.total === base.total) {
        usage.cost = {
          ...cost,
          input: cost.input * 2,
          output: cost.output * 2,
          cacheRead: cost.cacheRead * 2,
          cacheWrite: cost.cacheWrite * 2,
          total: cost.total * 2,
        };
      }
    }
    return { message: { ...message, usage } };
  });
}
