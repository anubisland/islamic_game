# islamic_game — رحلة الإيمان

Educational Islamic games (Arabic / English) built with React 19, TypeScript and Vite:
**رحلة الإيمان** (faith-journey quiz stages) and **المهندس المسلم** (Islamic geometry puzzles).

Live: https://islamic-games.elwazir.org/

## Develop

```bash
npm ci
npm run dev      # Vite dev server
npm run build    # type-check + production build into dist/
npm run lint
```

## Deploy

`scripts/deploy_elwazir.sh` builds with `BASE_PATH=/` and rsyncs `dist/` to the self-hosted server
behind https://islamic-games.elwazir.org (needs SSH access to `ssh.elwazir.org`).
GitHub Pages (`.github/workflows/pages.yml`) still builds on push to `main` with the default `/islamic_game/` base.
