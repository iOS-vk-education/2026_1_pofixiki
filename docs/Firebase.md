# Firebase

## Настройка консоли

1. Authentication → Sign-in method → включить **Email/Password**.
2. Firestore Database → создать базу.
3. Firestore → вкладка **Rules** → заменить всё блоком правил ниже и нажать «Опубликовать».
4. Скачать `GoogleService-Info.plist` (Project settings → Your apps → iOS) и положить в `Starosta/`. В git он не входит.

Коллекции заранее создавать не нужно: они появятся после первой записи из приложения.

## Схема данных

```
students/{uid}        lastName, firstName, middleName?, role, birthday?, groupID?
groups/{id}           name, university, inviteCode, headmanID, oddWeekStart
joinRequests/{uid}    groupID, lastName, firstName, middleName?, createdAt
```

- id документа студента и id его заявки совпадают с uid в Firebase Auth. Поэтому у студента не больше одной заявки.
- `role` — `Role.rawValue`: `student`, `headman`, `deputy`, `unionLeader`.
- Нет `groupID` — студент ещё не в группе.
- `inviteCode` — шесть символов, по нему студент находит группу.
- `oddWeekStart` — понедельник любой нечётной недели, от него считается чётность.
- Создание группы — одна пакетная запись: документ группы и у создателя `groupID` и `role = headman`.
- Принятие заявки — одна пакетная запись: у студента `groupID` и удаление заявки.

Чтение и запись — только в `Starosta/Services/Firebase/`. Документ переводится в модель через DTO и маппер (`StudentDTO`, `GroupDTO`, `JoinRequestDTO`).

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

    function incoming() {
      return request.resource.data;
    }

    function existing() {
      return resource.data;
    }

    function changedOnly(fields) {
      return incoming().diff(existing()).affectedKeys().hasOnly(fields);
    }

    function isHeadmanOf(groupID) {
      return get(/databases/$(database)/documents/groups/$(groupID)).data.headmanID == request.auth.uid;
    }

    match /students/{uid} {
      function newStudent() {
        let data = incoming();
        return data.keys().hasOnly(['lastName', 'firstName', 'middleName', 'role', 'birthday', 'groupID'])
          && data.lastName is string && data.lastName.size() > 0
          && data.firstName is string && data.firstName.size() > 0
          && data.role == 'student'
          && data.get('groupID', null) == null;
      }

      // Создатель группы ставит себе группу и роль старосты в одной записи с группой.
      function becomesHeadman() {
        return isOwner(uid)
          && existing().get('groupID', null) == null
          && changedOnly(['groupID', 'role'])
          && incoming().role == 'headman'
          && getAfter(/databases/$(database)/documents/groups/$(incoming().groupID)).data.headmanID == uid;
      }

      // Староста принимает заявку: студенту ставится группа из его заявки.
      function acceptedToGroup() {
        let requestPath = /databases/$(database)/documents/joinRequests/$(uid);
        return signedIn()
          && existing().get('groupID', null) == null
          && changedOnly(['groupID'])
          && exists(requestPath)
          && get(requestPath).data.groupID == incoming().groupID
          && isHeadmanOf(incoming().groupID);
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
      // TODO: права заместителя, передача роли старосты, выход из группы.
      allow update: if becomesHeadman() || acceptedToGroup();
      allow delete: if false;
    }

    match /groups/{groupID} {
      function newGroup() {
        let data = incoming();
        return data.keys().hasOnly(['name', 'university', 'inviteCode', 'headmanID', 'oddWeekStart'])
          && data.name is string && data.name.size() > 0
          && data.university is string && data.university.size() > 0
          && data.inviteCode is string && data.inviteCode.size() == 6
          && data.headmanID == request.auth.uid
          && data.oddWeekStart is timestamp;
      }

      allow read: if signedIn();
      allow create: if signedIn() && newGroup();
      allow update, delete: if false;
    }

    match /joinRequests/{uid} {
      function newRequest() {
        let data = incoming();
        return data.keys().hasOnly(['groupID', 'lastName', 'firstName', 'middleName', 'createdAt'])
          && exists(/databases/$(database)/documents/groups/$(data.groupID))
          && get(/databases/$(database)/documents/students/$(uid)).data.get('groupID', null) == null;
      }

      allow read: if signedIn();
      allow create: if isOwner(uid) && newRequest();
      // Заявку удаляет староста её группы (принял или отклонил).
      allow delete: if isOwner(uid) || isHeadmanOf(existing().groupID);
      allow update: if false;
    }
  }
}
```
