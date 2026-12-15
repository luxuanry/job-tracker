# Job Tracker

[English](README.md) | **Français**

Une application web fullstack pour suivre ses candidatures, de l'offre repérée jusqu'à la proposition d'embauche.
Je l'ai développée pour organiser ma propre recherche de stage en tant qu'étudiante à l'École 42 Paris, et je m’en sers tout au long de ma recherche.

![Tableau de bord avec des données de démonstration](docs/screenshot.png)

## Fonctionnalités

- **Vue d'ensemble** : chiffres clés (total, en cours, entretiens, offres), graphique d'activité par semaine, liste « à traiter » et dernières candidatures
- **Candidatures** : vue tableau ou cartes, recherche plein texte, filtres par statut et par date, tri
- **Pipeline** : tableau Kanban avec glisser-déposer entre sept étapes (À postuler, Envoyée, Réponse reçue, Entretien, Offre, Sans réponse, Refusée)
- **Statistiques** : taux de réponse, d'entretien et d'offre, candidatures par mois, répartition par statut, type de contrat et lieu
- **Panneau de détail** : changer le statut, noter son intérêt, ouvrir le lien de l'offre, joindre ou retirer le CV envoyé
- **Un CV par candidature** (PDF, DOC, DOCX), pour savoir quelle version a été envoyée
- **Trois langues** : anglais, français et chinois, modifiables en un clic (choix mémorisé, langue du navigateur utilisée par défaut)
- **Responsive** : la barre latérale devient une barre en haut sur petit écran, et les listes passent en cartes sur téléphone

| Pipeline | Statistiques |
|----------|--------------|
| ![Pipeline Kanban](docs/pipeline.png) | ![Page de statistiques](docs/analytics.png) |

## Stack technique

| Couche | Choix |
|--------|-------|
| Backend | Python, FastAPI, Pydantic pour la validation |
| Base de données | SQLite en SQL natif (requêtes paramétrées, contraintes CHECK, clés étrangères) |
| Frontend | Un seul fichier HTML : JavaScript natif, routage par hash, graphiques et icônes en SVG, sans framework ni étape de build |
| Design | Police Inter, petit design system (boutons, champs, badges, cartes, panneau, fenêtre modale, notifications) |
| Tests | pytest + TestClient de FastAPI |

## Lancer le projet en local

```bash
git clone https://github.com/luxuanry/job-tracker.git
cd job-tracker
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
uvicorn app:app --reload
```

Ouvrir ensuite http://127.0.0.1:8000. Documentation interactive de l'API : http://127.0.0.1:8000/docs

Sur macOS, on peut aussi double-cliquer sur `start.command` : il arrête un ancien serveur Job Tracker qui occuperait encore le port 8000 (ou choisit le port libre suivant), lance l'application et ouvre le navigateur.

### Essayer avec des données de démonstration

Toutes les entreprises de la démo sont fictives.

```bash
JOB_TRACKER_DB=demo.db python seed_demo.py
JOB_TRACKER_DB=demo.db uvicorn app:app --reload
```

### Lancer les tests

```bash
pip install -r requirements-dev.txt
pytest
```

## API

| Méthode | Route | Description |
|---------|-------|-------------|
| GET | /api/statuses | Valeurs de statut autorisées |
| GET | /api/stats | Nombre par statut et taux de réponse |
| GET | /api/applications | Liste (paramètres optionnels `?status=` et `&search=`) |
| POST | /api/applications | Créer une candidature |
| PATCH | /api/applications/{id} | Modifier certains champs (utilisé par le glisser-déposer) |
| DELETE | /api/applications/{id} | Supprimer une candidature |
| GET | /api/cvs | Lister les CV importés |
| POST | /api/cvs | Importer un CV (multipart, champ `file`, 10 Mo maximum) |
| GET | /api/cvs/{id}/file | Ouvrir ou télécharger un CV |

## Structure du projet

```
app.py            Couche HTTP : routes et validation avec Pydantic
db.py             Accès aux données uniquement (tout le SQL est ici)
seed_demo.py      Remplit une base séparée avec des candidatures fictives
static/index.html Le frontend en une seule page
start.command     Lanceur pour macOS (double-clic)
docs/             Captures d'écran
tests/            Tests de l'API et de la migration
```

## Choix de conception

- **Séparation des couches** : `db.py` ne connaît pas HTTP, `app.py` ne connaît pas SQL.
- **Validation à deux niveaux** : Pydantic refuse les entrées invalides avec une erreur 422 avant qu'elles n'atteignent la base, et les contraintes CHECK de SQLite protègent les données elles-mêmes.
- **Import de fichiers sécurisé** : les CV sont enregistrés sous un nom aléatoire, avec une liste d'extensions autorisées et une taille maximale ; le nom d'origine sert uniquement à l'affichage.
- **i18n légère** : les libellés statiques portent une clé `data-i18n` et les textes dynamiques passent par une fonction `t()`, donc ajouter une langue revient à ajouter un dictionnaire. Les dates suivent la langue choisie.
- **Retour immédiat** : déplacer une carte met le tableau à jour tout de suite, puis synchronise avec l'API ; erreurs et confirmations s'affichent dans de petites notifications.
- **Accessibilité** : navigation au clavier (Entrée ouvre un élément, Échap ferme les panneaux), focus visible, et respect de la réduction des animations.
- **Confidentialité** : la vraie base de données et les CV importés sont listés dans `.gitignore` et ne sont jamais publiés. Les captures d'écran utilisent les données fictives.

## Comment je l'ai construit

J'ai développé ce projet avec un assistant de code IA. Mon rôle a été de rédiger des spécifications précises (fonctionnalités, mise en page, design system), de relire chaque modification, de tester l'application avec la vraie API et de corriger ce qui ne correspondait pas. C'est aussi ma façon de travailler : réfléchir à ce que le produit doit faire, et garder la maîtrise du résultat.
