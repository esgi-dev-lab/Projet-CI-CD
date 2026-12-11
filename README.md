# Projet CI/CD

L’application Vue affiche un compteur interactif. Le Dockerfile compile le front avec Node.js et pnpm, puis Nginx sert les fichiers générés sur le port 80. La route `/about` reste accessible après un rechargement direct.

## Lancer l’application avec Docker

Depuis la racine du dépôt, avec Docker démarré :

```sh
docker build -t projet-ci-cd:local .
docker run --rm -p 127.0.0.1:8080:80 projet-ci-cd:local
```

Ouvrir [http://localhost:8080](http://localhost:8080), cliquer sur **Incrémenter**, puis ouvrir directement [http://localhost:8080/about](http://localhost:8080/about).

## Lancer les tests en local

Avec Node.js 24 et pnpm 12.8.1 :

```sh
pnpm install --frozen-lockfile
pnpm --filter front test:unit
```

## Publier une version

Une version se publie en poussant un tag `vX.Y.Z` sur `main` :

```sh
git checkout main
git pull
git tag v1.0.0
git push origin v1.0.0
```

Le tag lance le workflow **Release** (`.github/workflows/release.yml`) :

1. installation des dépendances et tests Vitest ;
2. build de l'image Docker ;
3. push sur le registry GitHub : `ghcr.io/esgi-dev-lab/projet-ci-cd:v1.0.0` ;
4. déploiement sur le serveur (job `deploy`, voir `deploy/README.md`).

Si un test échoue, le job s'arrête : aucune image n'est publiée et rien n'est déployé.

Le suivi se fait dans l'onglet **Actions**, et l'image apparaît dans **Packages**.

Chaque tag donne une image qui ne change plus. On ne réutilise jamais un numéro de version et on ne déploie jamais `latest`, c'est ce qui permet de revenir à une version précédente.

## Secrets

Aucun identifiant n'est écrit dans le code.

- Le push sur ghcr utilise le `GITHUB_TOKEN` fourni par GitHub, limité à `contents: read` et `packages: write`.
- Le déploiement utilise l'environment `production` (Settings → Environments), réservé à `main` et aux tags `v*` :

| Nom | Type | Rôle |
|---|---|---|
| `SSH_PRIVATE_KEY` | secret | clé SSH de l'utilisateur `deploy` sur le serveur |
| `SSH_KNOWN_HOSTS` | secret | empreinte du serveur |
| `ENV_FILE_CONTENT` | secret | contenu du `.env`, transformé en secret Docker versionné |
| `MASTER_HOST` | variable | adresse du serveur |

## Application en ligne

https://cicd.173-249-39-132.sslip.io
