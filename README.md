# Supervised Agents: code

Tested code examples for the book *Supervised Agents: reliable AI agents on Erlang/OTP*.

Each chapter is a rebar3 app under `apps/`. Every example in the book is backed by a test, and the examples run offline against a scripted model, so you need no API key.

```
rebar3 ct
```

| Chapter | App |
| --- | --- |
| 2. One run, one supervision tree | `apps/ch02_one_run` |

Requires Erlang/OTP 29 and rebar3 (see `.tool-versions`).

## Licence

Apache-2.0. Copy what you need.
