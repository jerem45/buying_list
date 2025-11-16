# 📚 Buying List

**Buying List** est une application mobile simple développée avec **Flutter** permettant de créer et gérer une liste d’achats.  
L’objectif principal du projet est d’apprendre la gestion d’état, les formulaires, les listes dynamiques et l’organisation d’un projet Flutter complet.

---

## 🎯 Objectifs du projet

- Apprendre à structurer une application Flutter
- Manipuler des listes dynamiques (ajout / suppression)
- Gérer un formulaire avec `TextField` et validation
- Mettre à jour l’interface avec `setState`
- Créer des widgets personnalisés
- Comprendre les interactions utilisateur
- Construire une interface simple et efficace

---

## 🧩 Fonctionnalités

- Ajouter un élément dans la liste d’achats
- Saisir un nom, une quantité, une catégorie (selon ton projet)
- Afficher les éléments ajoutés
- Supprimer un élément
- UI simple, moderne et lisible
- Mise en page responsive
- Data model propre et structuré

---

## 🛠️ Technologies utilisées

- **Flutter**
- **Dart**
- Widgets **Material**
- `TextField`, `TextFormField`, `Form`
- ListView & gestion d’état avec `setState`

---

### Accueil
![Accueil](assets/screenshots/home.png)

### Ajouter un élément
![Add Item](assets/screenshots/add.png)

### Choix de la catégories
![Items List](assets/screenshots/add_cat.png)

### Liste des achats
![Items List](assets/screenshots/list.png)

---

## 🧱 Architecture simple du projet

```text
lib/
 ├─ main.dart                     # Point d'entrée de l'application
 ├─ models/
 │    └─ item.dart                # Modèle d'un élément d'achat
 ├─ widgets/
 │    ├─ item_input.dart          # Formulaire d'ajout
 │    └─ items_list.dart          # Liste d’affichage des éléments
 └─ screens/
      └─ home_screen.dart         # Écran principal de l'application

