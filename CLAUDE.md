# supervised-agents

Code examples for the book *Supervised Agents: reliable AI agents on Erlang/OTP* by Daniel Widgren. Public, Apache-2.0, so readers can copy any example.

## Layout
- rebar3 umbrella, one app per chapter: `apps/chNN_<slug>/`, modules prefixed `chNN_`.
- Every example the book prints is backed by a Common Test case in that app's `test/`. If the book shows it, a test runs it.
- Examples run offline against `gakudan_llm_stub`, so CI needs no API keys and results are deterministic.

## Rules
- Daniel writes the book text. Code here is examples and tests only; never draft chapter prose in this repo.
- Book libraries come from Hex at an exact version (gakudan "0.6.4"; sekisho is the Hex package `sekisho_erl`), never a git branch. Bumping a pin means re-running every chapter suite and checking the printed examples still match.
- Assert on what the library actually does, observed in a test run, not on what its docs or memory say.
- Erlang first. Elixir versions of key examples go in the appendix app when it exists.
