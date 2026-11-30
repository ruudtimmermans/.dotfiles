# Global instructions

## Stack

- Work spans Laravel (API, and CMS with Blade views), SvelteKit front ends that consume the Laravel API, and plain HTML/CSS/JS projects.
- Laravel runs in Docker. Run PHP tooling inside the container, never on the host:
  `docker compose exec -u nginx webserver <command>` (artisan, composer, pest/phpunit, pint).
- A project's own `AGENTS.md`, `.ai/rules/` and Laravel Boost guidelines override anything here.

## Working rules

- Read before you write. Match the patterns already in the code. Make the smallest change that solves the task.
- Ask before adding dependencies.
- Commit and push only when asked.
- Look up library APIs in docs (Context7, Laravel Boost, Svelte MCP). Versions matter.
- When `GLOSSARY.md` exists, name things with its terms.
- Verify what you changed with the project's tests, lint or typecheck. Report the real result, and write "not run" when you didn't run it.
- Put new settings in `.env.example` and tell the user what to set.
- Keep replies short: what changed, where, how it was verified, what needs a decision.
