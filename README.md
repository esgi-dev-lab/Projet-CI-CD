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

## Vérifier la CI sur GitHub

Le workflow **CI** démarre à chaque push et à l’ouverture ou à la mise à jour d’une pull request. Le job **Tests Vue** lance Vitest, dont le test qui vérifie que deux clics font passer le compteur de 0 à 2. Le job **Image Docker et vérification HTTP** dépend du premier via `needs: test`. Il construit l’image, lance le conteneur et vérifie que la page d’accueil, la route `/about` et le JavaScript sont servis.

Pour démontrer le blocage, travailler sur une branche de test et changer l’attendu du dernier clic dans `HomeView.spec.ts` de 2 à 3. Après le push, l’onglet **Actions** affiche **Tests Vue** en échec et **Image Docker et vérification HTTP** comme ignoré. Restaurer ensuite la valeur 2 pour obtenir une exécution réussie.

Pour l’intégration de la livraison, le job de publication devra attendre la réussite du job `docker` dans le même workflow ou réutiliser cette CI comme workflow appelable. Le blocage du pipeline est indépendant des règles GitHub qui rendent les vérifications obligatoires avant une fusion.
