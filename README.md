# ji-pprog-2024



## Match 3 x Rogue-Like : Candy Rogue

Le projet est de faire un jeu Match 3 avec des éléments de Rogue-Like. Le jeu s'appelle "Candy Rogue".

Un "Match 3" est un jeu dans le même style que Candy Crush. Il y a une grille avec des éléments, et aligner 3 ou plus de ces éléments les fait disparaitre pour gagner des points.

Un "Rogue-Like" est un jeu inspiré des mécaniques du jeu Rogue. C'est un type de jeu où le joueur va progresser dans sa partie, en débloquant des choses (comme des améliorations, des pouvoirs, de l'équipement...) sur son chemin, jusqu'à ce que la partie se termine. A la prochaine partie du joueur, aucun des éléments débloqués n'est sauvegardé, donc chaque partie repart de zéro.

# Principe du jeu

Le jeu est un enchainement de combats d'ennemis.
Pour affronter un ennemi, le joueur dispose d'un plateau avec des cases de couleur. En alignant une couleur, le joueur peut faire disparaitre cet alignement et ainsi se soigner (Rouge) ou infliger des dégâts à l'ennemi (Vert, Bleu, Jaune). La puissance des différentes couleurs est affichée à l'écran. Plus la valeur est élevé, plus la couleur aura un effet puissant.

Pour effectuer un alignement, le joueur doit cliquer sur 2 cases adjacentes. Elles ne seront échangées que si un alignement se crée en échangeant ces 2 cases, sinon rien ne se passe. Après avoir échangé 2 pièces, les alignements créés disparaissent et leurs effets s'appliquent, puis les pièces ayant des cases vides en dessous vont tomber. Si de nouveaux alignements sont créés de la sorte, alors le processus se répète.

Lorsque tous les alignements sont résolus, soit l'ennemi est vaincu et on passe à l'ennemi suivant, soit il ne l'est pas et attaque. Un texte à l'écran affiche l'action de l'ennemi.

Une fois un ennemi vaincu, le joueur passe à l'étage suivant. Son plateau est alors réinitialisé, et un nouveau monstre apparait.

Tous les 5 étages, l'ennemi est un boss. Il a plus de vie et inflige plus de dégâts. Une fois un boss vaincu, le joueur peut choisir une couleur à améliorer ou augmenter ses PV. Tous les boss vaincus augmentent la puissance et la vie des futurs ennemis. Le jeu devient donc progressivement plus difficile à chaque boss vaincu.

Le joueur perd la partie si sa vie tombe à 0 ou moins, ou s'il prend trop de temps pour battre l'ennemi actuel. Le nombre de coups maximum pour vaincre chaque ennemi est affiché à tout moment sur l'écran.

# But du jeu

Battre les ennemis et aller le plus loin possible.

L'étage actuel est écrit en haut de l'écran. Le but est donc pour le joueur d'aller le plus loin possible, et battre son meilleur score.


# Testabilité

?

# Lancement
dune build puis dune exec jeu

