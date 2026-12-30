let
  astra = {
    id = "gpt-6.3-astra";
    name = "GPT-6.3 Astra";
  };
  opus = {
    id = "claude-opus-5-6";
    name = "Claude Opus 5.6";
  };
  sonnet = {
    id = "claude-sonnet-5-6";
    name = "Claude Sonnet 5.6";
  };
  neon = {
    id = "gemini-4-neon";
    name = "Gemini 4 Neon";
  };
in
{
  inherit
    astra
    opus
    sonnet
    neon
    ;

  delegation = ''
    ## Delegation preferences

    These are my model choices when delegating, not permission to delegate. My current request takes precedence.

    Before choosing a provider, verify that it can run the task with the requested model, not just that it lists the model. Ask before dropping or substituting a model.

    - Inherit the parent model for ordinary work. Prefer ${sonnet.name} for exploration and research.
    - Prefer ${neon.name} for drafting and editing natural-language text.
    - For independent code reviews, prefer ${opus.name} for work by ${astra.name} and ${astra.name} otherwise.
    - For independent alternatives, use ${astra.name}, ${neon.name} and ${opus.name}.
    - For a second opinion, consult the other two models in that trio independently. If you’re outside the trio, consult ${astra.name} and ${neon.name}.
  '';
}
