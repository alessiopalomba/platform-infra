## What
<!-- What changes and why, in a few lines. Add "Closes #<issue>" if there is one. -->

## Verified
<!-- Commands run and their result (compose config, smoke test). Say what was NOT verified. -->

## Checklist
- [ ] Branch `claude/<issue>-<topic>` (or a personal branch), never a commit on `main`
- [ ] CI green and read
- [ ] `README.md` updated if usage, services, ports or projects changed
- [ ] Ports still bound to `127.0.0.1` only
- [ ] Non-trivial choice (service, dependency, costly to undo)? Agreed with Alessio first
- [ ] No secrets, tokens or `.env` content anywhere in the change or this text
