<div align="center">

<img src="services/front/src/assets/logo.svg" alt="Logo" width="96" height="96">

# Projet CI/CD

**Une application Vue testée, publiée et déployée automatiquement, du commit jusqu'à la production.**

[![CI](https://github.com/esgi-dev-lab/Projet-CI-CD/actions/workflows/ci.yml/badge.svg)](https://github.com/esgi-dev-lab/Projet-CI-CD/actions/workflows/ci.yml)
[![Release](https://github.com/esgi-dev-lab/Projet-CI-CD/actions/workflows/release.yml/badge.svg)](https://github.com/esgi-dev-lab/Projet-CI-CD/actions/workflows/release.yml)
[![Version](https://img.shields.io/github/v/tag/esgi-dev-lab/Projet-CI-CD?label=version&color=42b883)](https://github.com/esgi-dev-lab/Projet-CI-CD/tags)
![Docker Swarm](https://img.shields.io/badge/Docker-Swarm-2496ED)

**[Ouvrir l'application en ligne](https://cicd.173-249-39-132.sslip.io)**

</div>

Chaque modification du code est testée et l'image Docker est construite
automatiquement. Quand on pousse un tag de version, l'image est publiée sur le
GitHub Container Registry puis déployée sur un serveur Docker Swarm. Si la
nouvelle version ne démarre pas correctement, le serveur revient tout seul à
la précédente.

```
Code modifié → Tests → Image Docker → Registry → Déploiement → Application accessible
```

## Le pipeline

| Étape | Déclencheur | Ce qui se passe |
|---|---|---|
| **CI** | chaque push et pull request | tests Vitest, puis build de l'image et vérification des routes HTTP |
| **Release** | tag `v*` | tests, build de l'image, push sur `ghcr.io/esgi-dev-lab/projet-ci-cd:<version>` |
| **Deploy** | à la suite de Release, ou à la main | connexion SSH au serveur, `docker stack deploy`, vérification de `/health` |
| **Rollback** | healthcheck en échec, ou à la main | Swarm remet l'image et le secret de la version précédente |

Chaque étape attend la réussite de la précédente : un test en échec bloque
tout ce qui suit, rien n'est publié ni déployé.

## Publier une version

Depuis `main`, créer et pousser un tag :

```sh
git checkout main
git pull
git tag v1.0.0
git push origin v1.0.0
```

Le workflow **Release** lance les tests, construit l'image, la publie sous
`ghcr.io/esgi-dev-lab/projet-ci-cd:v1.0.0` puis la déploie. Le suivi se fait
dans l'onglet **Actions**, l'image apparaît dans **Packages**, et la nouvelle
version est en ligne à la fin du job `deploy`.

Une version publiée ne change plus : on ne réutilise jamais un numéro et on
ne déploie jamais `latest`. C'est ce qui rend le retour arrière possible.

## Revenir à une version précédente

**Automatiquement** : la stack Swarm utilise `failure_action: rollback`. Si la
nouvelle version ne passe pas son healthcheck dans les 30 secondes, Swarm
remet l'ancienne et le job passe en rouge.

**À la main** : onglet **Actions** → **Deploy** → **Run workflow**, sur `main` :

| Action | Version | Résultat |
|---|---|---|
| `rollback` | vide | revient à la dernière version déployée avec succès |
| `deploy` | `v0.1.0` | redéploie cette version précise |

Testé en conditions réelles : `v0.2.0` déployée, rollback vers `v0.1.0`, puis
retour en `v0.2.0`.

## Secrets

Aucun identifiant n'est écrit dans le code.

- Le push sur ghcr utilise le `GITHUB_TOKEN` fourni par GitHub, limité à
  `contents: read` et `packages: write`.
- Le déploiement utilise l'environment **production**, réservé à `main` et
  aux tags `v*` :

| Nom | Type | Rôle |
|---|---|---|
| `SSH_PRIVATE_KEY` | secret | clé SSH de l'utilisateur `deploy` sur le serveur |
| `SSH_KNOWN_HOSTS` | secret | empreinte du serveur |
| `ENV_FILE_CONTENT` | secret | contenu du `.env`, transformé en secret Docker versionné |
| `MASTER_HOST` | variable | adresse du serveur |

Côté serveur, la clé SSH ne peut lancer qu'un seul script : déployer une
version, faire un rollback ou afficher l'état. Pas de shell, pas d'autre
commande Docker.

## Lancer en local

Avec Docker :

```sh
docker build -t projet-ci-cd:local .
docker run --rm -p 127.0.0.1:8080:80 projet-ci-cd:local
```

L'application est sur http://localhost:8080 et http://localhost:8080/health
répond `ok`.

Tests, avec Node.js 24 et pnpm 12.8.1 :

```sh
pnpm install --frozen-lockfile
pnpm --filter front test:unit
```

## Structure

| Chemin | Rôle |
|---|---|
| `services/front/` | application Vue 3 + Vite et ses tests |
| `Dockerfile`, `docker/nginx.conf` | build avec pnpm, puis Nginx sur le port 80 avec `/health` et un `HEALTHCHECK` |
| `.github/workflows/ci.yml` | intégration continue |
| `.github/workflows/release.yml` | publication de l'image |
| `.github/workflows/deploy.yml` | déploiement et retour arrière |
| `deploy/` | fichiers du serveur : stack Swarm, script de déploiement, installation ([détails](deploy/README.md)) |

**Stack :** Vue 3, Vite, Vitest, pnpm, Nginx, Docker, Docker Swarm, GitHub
Actions et GitHub Container Registry.

## Équipe

| Partie | Membre |
|---|---|
| Application, Dockerfile, intégration continue | [AlexandreSag](https://github.com/AlexandreSag) |
| Publication de l'image, gestion des secrets | [Lenular91](https://github.com/Lenular91) |
| Serveur, déploiement, retour arrière | [izigower](https://github.com/izigower) |

Projet réalisé dans le cadre du cours d'Intégration et Déploiement Continu à l'ESGI.
