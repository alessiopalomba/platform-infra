# platform-infra
Docker compose condiviso, Kubernetes locale, CI riusabile

## Postgres locale

Un solo Postgres (immagine `postgres:18.6`) per tutte le app in `C:\dev\apps`, con un database e un utente per progetto.
Serve solo per far girare le app in locale: i test delle app usano Testcontainers (ADR 0004 di `app-hevy-insights`).

| Progetto | Database | Utente | Password (variabile in `.env`) |
|---|---|---|---|
| app-hevy-insights | `hevy_insights` | `hevy_insights` | `HEVY_INSIGHTS_DB_PASSWORD` |

### Primo avvio
1. Avvia Docker Desktop.
2. Copia `.env.example` in `.env` e metti le password prese dal gestore di password. `.env` non va mai in Git.
3. `docker compose up -d --wait`
4. Verifica: `bash scripts/smoke-test.sh` (da Git Bash).

La porta 5432 è aperta solo su `127.0.0.1`. URL JDBC per un'app: `jdbc:postgresql://localhost:5432/hevy_insights`.

### Uso quotidiano
- Fermare: `docker compose stop`. I dati restano nel volume `platform_postgres-data`.
- Ripartire: `docker compose up -d --wait`.
- **Cancellare tutti i dati**: `docker compose down -v`. Irreversibile.

### Aggiungere un progetto
Gli script in `postgres/init/` girano **solo al primo avvio**, quando il volume è vuoto.
Per un nuovo progetto: aggiungere uno script `NN-<progetto>.sh` sul modello di `10-hevy-insights.sh`, la sua password in `.env.example` e in `compose.yaml`, e una riga nella tabella sopra.
Su un volume già esistente lo script non parte da solo: va eseguito a mano con
`docker compose exec postgres bash /docker-entrypoint-initdb.d/NN-<progetto>.sh`.
