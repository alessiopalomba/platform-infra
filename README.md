# platform-infra

[![CI](https://github.com/alessiopalomba/platform-infra/actions/workflows/ci.yml/badge.svg)](https://github.com/alessiopalomba/platform-infra/actions/workflows/ci.yml) ![Docker Compose](https://img.shields.io/badge/Docker%20Compose-2496ed) ![Postgres 18](https://img.shields.io/badge/Postgres%2018-4169e1)

Docker compose condiviso, Kubernetes locale, CI riusabile

## Postgres locale

Un solo Postgres (immagine `postgres:18.6`) per tutte le app in `C:\dev\apps`, con un database e un utente per progetto.
Serve solo per far girare le app in locale: i test delle app usano Testcontainers (ADR 0004 di `app-ghisa`).

| Progetto | Database | Utente | Password (variabile in `.env`) |
|---|---|---|---|
| app-ghisa | `ghisa` | `ghisa` | `GHISA_DB_PASSWORD` |

### Primo avvio
1. Avvia Docker Desktop.
2. Copia `.env.example` in `.env` e metti le password prese dal gestore di password. `.env` non va mai in Git.
3. `docker compose up -d --wait`
4. Verifica: `bash scripts/smoke-test.sh` (da Git Bash).

La porta 5432 è aperta solo su `127.0.0.1`. URL JDBC per un'app: `jdbc:postgresql://localhost:5432/ghisa`.

### Uso quotidiano
- Fermare: `docker compose stop`. I dati restano nel volume `platform_postgres-data`.
- Ripartire: `docker compose up -d --wait`.
- **Cancellare tutti i dati**: `docker compose down -v`. Irreversibile.

### Aggiungere un progetto
Gli script in `postgres/init/` girano **solo al primo avvio**, quando il volume è vuoto.
Per un nuovo progetto: aggiungere uno script `NN-<progetto>.sh` sul modello di `10-ghisa.sh`, la sua password in `.env.example` e in `compose.yaml`, e una riga nella tabella sopra.
Su un volume già esistente lo script non parte da solo: va eseguito a mano con
`docker compose exec postgres bash /docker-entrypoint-initdb.d/NN-<progetto>.sh`.

**Volume creato prima della rinomina in Ghisa (2026-12-23):** il database e l'utente si chiamavano `hevy_insights`. Per rinominarli senza perdere i dati, con il container acceso e `GHISA_DB_PASSWORD` nel `.env`:
```bash
docker compose exec -T postgres psql -U postgres -c 'ALTER DATABASE hevy_insights RENAME TO ghisa;' -c 'ALTER ROLE hevy_insights RENAME TO ghisa;'
```

## Configurazione standard dei repository GitHub

`scripts/configure-github-repo.sh` applica a un repository la configurazione decisa nell'ADR 0012 di `app-ghisa`. Un repository template copia i file, non le impostazioni: lo script va lanciato per ogni nuovo repository, e di nuovo se ne cambia la visibilità. Si può rilanciare senza problemi.

```
bash scripts/configure-github-repo.sh alessiopalomba/<repository>
```

Serve la GitHub CLI con un account amministratore del repository (`gh auth status`). Con `REQUIRED_CHECKS="<job> <job>"` si cambiano i job di CI obbligatori, separati da spazi (default `build`; il mutation testing non gira sulle pull request, workspace-docs ADR 0005).

| Cosa | Repository pubblico | Repository privato (piano Free) |
|---|---|---|
| Cancellazione del branch dopo il merge, pulsante "Update branch" | sì | sì |
| Auto-merge | sì | non disponibile (lo script lo chiede, GitHub lo lascia spento: visto su `template-spring-app` il 2026-11-06) |
| Avvisi e aggiornamenti di sicurezza Dependabot | sì | sì |
| Secret scanning con push protection, segnalazione privata delle vulnerabilità | sì | non disponibile |
| CodeQL (default setup, suite estesa) | sì, dopo il primo push di codice | non disponibile |
| Ruleset `protect-main`: solo PR, job `build` verde, niente force push né cancellazione | sì | non disponibile |

I nuovi progetti si creano con `scripts/new-project.sh` di `template-app` (repository privato); `template-spring-app` è archiviato.
