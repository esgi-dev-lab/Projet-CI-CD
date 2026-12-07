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
