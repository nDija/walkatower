# WalkATower · Prototype Roblox Studio 0.1

## Ouvrir le prototype

1. Dans Roblox Studio, ouvrez **Fichier → Ouvrir depuis un fichier** et sélectionnez `WalkATower.rbxlx`.
2. Lancez **Test (F5)** pour insérer votre avatar. Le serveur génère le refuge, la tour et les arènes pendant le test. Un espace vide en mode édition est donc normal.
3. Sélectionnez une classe et une difficulté. Cliquez sur **Entrer dans la tour**. Vous pouvez fermer le menu pour explorer le refuge et le rouvrir avec **Menu solo** ou en interagissant avec le portail.

[Modes de test dans Roblox Studio](https://create.roblox.com/docs/studio/testing-modes)

### Installer les scripts dans une autre place

| Fichier | Objet à créer dans l’explorateur |
|---|---|
| `WalkATowerServer.luau` | `Script` nommé `WalkATowerServer` dans `ServerScriptService` |
| `WalkATowerClient.luau` | `LocalScript` nommé `WalkATowerClient` dans `StarterPlayer → StarterPlayerScripts` |

Copiez le contenu des fichiers dans les objets correspondants. Faites le premier essai dans une place vide. Les deux scripts utilisent leur propre événement réseau, créé automatiquement. Le serveur règle l’éclairage global et construit le décor autour de l’origine.

## Parties solo

Le **Guerrier** commence avec une épée, des plaques, 150 PV et trois potions de vie. Le **Magicien** commence avec un bâton, des tissus, 100 PV, 150 points de mana et trois potions de chaque type. L’armure réduit les dégâts reçus. Le bâton atteint plus loin et consomme du mana, qui se régénère en combat.

| Action | PC | Écran tactile |
|---|---|---|
| Attaquer l’ennemi à portée le plus proche | **F**, clic gauche ou bouton | **Attaquer** |
| Boire une potion de vie | **1** | **Vie** |
| Boire une potion de mana | **2** | **Mana** |
| Passer à l’étage suivant | **N** ou **Monter** | **Monter** |

| Difficulté | PV ennemis | Dégâts ennemis | XP gagnée |
|---|---:|---:|---:|
| Facile | ×0,75 | ×0,75 | ×1 |
| Normal | ×1 | ×1 | ×1,25 |
| Difficile | ×1,5 | ×1,5 | ×1,75 |
| Cauchemar | ×2,5 | ×2 | ×2,5 |

Les étages ordinaires opposent sept Squelettes et trois Chevaliers déchus. Tous les dix étages, le Gardien combat seul. Ses ondes deviennent plus fréquentes sous la moitié de ses PV. Écartez-vous des disques rouges avant l’impact. Chaque élimination donne de l’XP. Un étage terminé rend une partie de la vie et remplit le mana. Le Gardien donne des potions et un bonus de dégâts pour la partie en cours.

## Vérifications dans Studio

1. **Refuge et classes.** En F5, vérifiez la tour à l’horizon, le portail et les torches. Alternez entre Guerrier et Magicien. Vérifiez le changement visuel d’équipement et les PV affichés.
2. **Difficultés.** Lancez la première salle en Normal, puis en Cauchemar après un retour au refuge. Le premier Squelette doit afficher respectivement 50 puis 125 PV. Une élimination vaut respectivement 13 puis 25 XP.
3. **Combat et potions.** Essayez une attaque hors de portée, puis à portée. Avec le Magicien, vérifiez la baisse puis la régénération du mana. Buvez une potion lorsque la jauge correspondante est partiellement vide. Le compteur doit diminuer d’une unité.
4. **Progression.** À l’étage 1, vérifiez le compteur de dix ennemis, puis éliminez-les. **Monter** doit apparaître après la dernière élimination. L’étage 2 doit commencer avec dix ennemis et le record doit indiquer 1.
5. **Boss et boucle.** Pour un test rapide, arrêtez la simulation et passez `STUDIO_START_FLOOR` à `10` dans le script serveur, puis relancez F5 et choisissez **Facile**. Vérifiez le Gardien seul, les annonces au sol, la deuxième phase à mi-vie, la récompense et la transition vers dix ennemis à l’étage 11. Remettez la valeur à `1` pour rejouer la progression complète.
6. **Fin de partie.** Vérifiez le retour au refuge après une mort et via le bouton de retour. Relancez une partie et vérifiez que le niveau repart à 1 et que le record de session reste affiché. En test local avec deux clients, lancez deux parties et vérifiez que les compteurs évoluent indépendamment.
7. **Mobile.** Dans l’émulateur d’appareil de Studio, passez en portrait puis en paysage. Vérifiez que les boutons restent accessibles, puis essayez le déplacement, l’attaque et les potions.

## Périmètre du prototype

Le décor, l’équipement et les ennemis sont construits avec des formes Roblox. Les arènes générées reprennent un même plan, avec une montée de l’altitude à l’intérieur de chaque cycle. La forge et l’alchimiste servent de repères visuels. Les combats sont solo, même lorsque plusieurs joueurs partagent le refuge. Le record est conservé pendant la session. La sauvegarde persistante, le classement global, la coopération, les boutiques et l’inventaire complet restent à développer. Les valeurs de combat demandent un équilibrage en jeu.
