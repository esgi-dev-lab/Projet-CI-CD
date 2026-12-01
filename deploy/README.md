# Déploiement (personne C)

`git tag vX.Y.Z && git push --tags` → `release.yml` (tests, image `ghcr.io/alexandresag/projet-ci-cd:vX.Y.Z`) → `deploy.yml` (SSH sur le manager Swarm, `docker stack deploy`).

En ligne : https://cicd.173-249-39-132.sslip.io

## Sur le serveur

- Swarm mono-nœud, n'écoute qu'en local (`127.0.0.1:2377`), pool `10.200.0.0/16`.
- Utilisateur `deploy` sans mot de passe. Sa clé est bridée (`restrict,command=`) : elle ne peut lancer que `/usr/local/bin/cicd-deploy` avec `deploy vX.Y.Z`, `rollback`, `status` ou `versions`. Pas de shell, pas d'autre commande Docker.
- La stack (`stack.yml`) reste sur le serveur dans `/opt/cicd/projet-ci-cd/`, la CI ne peut pas en envoyer une autre.
- Le `.env` arrive par l'entrée standard et devient le secret Docker `appenv_vX.Y.Z`, monté dans `/run/secrets/app.env`.
- nginx + certbot → `127.0.0.1:8090` → port 80 du conteneur.

## Retour arrière

- **Automatique** : `failure_action: rollback`. Si le conteneur ne devient pas healthy (HEALTHCHECK du Dockerfile) dans les 30 s, Swarm remet l'ancienne version. Le job échoue alors en rouge.
- **Manuel** : Actions → Deploy → Run workflow
  - `rollback` : revient à la dernière version qui s'est déployée correctement ;
  - `deploy` + `v1.0.0` : redéploie n'importe quelle version précise.
- Jamais de `latest` : chaque version a son image et son secret, les 5 dernières sont gardées.

## Secrets (environment `production`)

| Nom | Type | Contenu |
|---|---|---|
| `SSH_PRIVATE_KEY` | secret | clé privée de l'utilisateur `deploy` |
| `SSH_KNOWN_HOSTS` | secret | `ssh-keyscan -t ed25519 173.249.39.132` |
| `ENV_FILE_CONTENT` | secret | contenu du `.env` |
| `MASTER_HOST` | variable | `173.249.39.132` |

## Pour A

Image servie sur le **port 80**, `GET /health` répond 200, et un `HEALTHCHECK` dans le Dockerfile (sans lui, pas de rollback auto sur une appli qui démarre mais ne marche pas).
