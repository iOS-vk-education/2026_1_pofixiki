# Firebase

## Настройка консоли

1. Authentication → Sign-in method → включить **Email/Password**.
2. Firestore Database → создать базу.
3. Firestore → вкладка **Rules** → заменить всё блоком правил ниже и нажать «Опубликовать».
4. Скачать `GoogleService-Info.plist` (Project settings → Your apps → iOS) и положить в `Starosta/`. В git он не входит.

Коллекции заранее создавать не нужно: они появятся после первой записи из приложения.

## Схема данных

```
students/{uid}      lastName, firstName, middleName?, role, birthday?, groupID?
```

- id документа студента совпадает с его uid в Firebase Auth.
- `role` — `Role.rawValue`: `student`, `headman`, `deputy`, `unionLeader`.
- Нет `groupID` — студент ещё не в группе.

Чтение и запись — только в `Starosta/Services/Firebase/`. Документ переводится в модель через DTO и маппер (`StudentDTO`, `StudentMapper`).

## Правила

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {

    function signedIn() {
      return request.auth != null;
    }

    function isOwner(uid) {
      return signedIn() && request.auth.uid == uid;
    }

    match /students/{uid} {
      function newStudent() {
        let data = request.resource.data;
        return data.keys().hasOnly(['lastName', 'firstName', 'middleName', 'role', 'birthday', 'groupID'])
          && data.lastName is string && data.lastName.size() > 0
          && data.firstName is string && data.firstName.size() > 0
          && data.role == 'student'
          && data.get('groupID', null) == null;
      }

      function myGroupID() {
        return get(/databases/$(database)/documents/students/$(request.auth.uid)).data.get('groupID', null);
      }

      // Свой профиль и профили одногруппников. Студента без группы видит только он сам.
      allow read: if isOwner(uid)
        || (signedIn() && resource.data.get('groupID', null) != null
            && resource.data.groupID == myGroupID());
      // При регистрации студент создаёт только свой профиль: роль «студент», без группы.
      allow create: if isOwner(uid) && newStudent();
      // TODO: разрешить старосте менять группу и роль при создании группы и принятии заявки.
      allow update, delete: if false;
    }
  }
}
```
