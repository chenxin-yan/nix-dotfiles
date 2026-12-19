let
  astra = {
    id = "gpt-6.3-astra";
    name = "GPT-6.3 Astra";
  };
  opus = {
    id = "claude-opus-5-5";
    name = "Claude Opus 5.5";
  };
  neon = {
    id = "gemini-4-neon";
    name = "Gemini 4 Neon";
  };
  fable = "Claude Fable 5.2";
in
{
  inherit astra opus neon;

  delegation = ''
    ## Delegation preferences

    These are my model choices when delegating, not permission to delegate. My current request takes precedence. Check live availability and ask before substituting a model.

    - Inherit the parent model for ordinary work. Prefer ${opus.name} for exploration and research.
    - Prefer ${neon.name} for drafting and editing prose intended for people.
    - For independent code reviews, prefer ${neon.name} for work by ${astra.name} and ${astra.name} otherwise.
    - For a second opinion, use ${neon.name} unless you are ${neon.name}. Then use ${astra.name}.
    - For independent alternatives, use ${astra.name}, ${neon.name} and ${fable}.
  '';
}
