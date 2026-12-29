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
lessons/{id}          groupID, subject, type, room, teacher, start, end
notes/{lessonID}      text, authorName, updatedAt
attendance/{lessonID_studentID}   lessonID, studentID, status, markedAt?
appeals/{lessonID_studentID}      lessonID, groupID, studentID, comment, createdAt, status, rejectionReason?
```

- id документа студента и id его заявки совпадают с uid в Firebase Auth. Поэтому у студента не больше одной заявки.
- `role` — `Role.rawValue`: `student`, `headman`, `deputy`, `unionLeader`.
- Нет `groupID` — студент ещё не в группе.
- `inviteCode` — шесть символов, по нему студент находит группу.
- `oddWeekStart` — понедельник любой нечётной недели, от него считается чётность.
- Создание группы — одна пакетная запись: документ группы и у создателя `groupID` и `role = headman`.
- Принятие заявки — одна пакетная запись: у студента `groupID` и удаление заявки.
- `type` пары — `LessonType.rawValue`: `lecture`, `seminar`, `lab`.
- Пары читаются запросом только по `groupID`, по датам их фильтрует приложение. Запрос по группе и диапазону дат потребовал бы составного индекса в консоли.
- `status` отметки — `AttendanceStatus.rawValue`: `present`, `absent`, `appealed`. Нет документа — студента ещё не отметили.
- `status` жалобы — `AppealStatus.rawValue`: `pending`, `accepted`, `rejected`.
- Отправка жалобы — одна пакетная запись: документ жалобы и у отметки `status = appealed`.

## Как завести пары в консоли

Экрана для расписания пока нет, пары добавляются вручную: Firestore → `lessons` → Add document → Auto-ID.

| Поле | Тип | Пример |
|---|---|---|
| `groupID` | string | id документа группы из `groups` |
| `subject` | string | Теория вероятностей |
| `type` | string | `lecture`, `seminar` или `lab` |
| `room` | string | 218 Л |
| `teacher` | string | Смирнова Е. А. |
| `start` | timestamp | начало пары |
| `end` | timestamp | конец пары |

Чтобы на показе была «текущая пара», поставь одной паре `start` чуть раньше и `end` чуть позже времени показа. Заметку к паре можно добавить так же: `notes`, id документа — id пары, поля `text` (string), `authorName` (string), `updatedAt` (timestamp).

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

    match /lessons/{lessonID} {
      allow read: if signedIn();
      // Пары пока заводятся в консоли, а консоль правила не проверяет.
      allow write: if false;
    }

    match /notes/{lessonID} {
      allow read: if signedIn();
      // TODO: экран 17 «Заметка к паре».
      allow write: if false;
    }

    match /attendance/{recordID} {
      function lessonGroupID(lessonID) {
        return get(/databases/$(database)/documents/lessons/$(lessonID)).data.groupID;
      }

      // Староста ставит отметки на парах своей группы.
      function markedByHeadman() {
        let data = incoming();
        return data.keys().hasOnly(['lessonID', 'studentID', 'status', 'markedAt'])
          && recordID == data.lessonID + '_' + data.studentID
          && data.status in ['present', 'absent']
          && isHeadmanOf(lessonGroupID(data.lessonID));
      }

      // Студент обжалует свою отметку «Не был» в одной записи с жалобой.
      function appealedByStudent() {
        return isOwner(existing().studentID)
          && changedOnly(['status'])
          && existing().status == 'absent'
          && incoming().status == 'appealed'
          && existsAfter(/databases/$(database)/documents/appeals/$(recordID));
      }

      allow read: if signedIn();
      allow create: if signedIn() && markedByHeadman();
      allow update: if signedIn() && (markedByHeadman() || appealedByStudent());
      allow delete: if false;
    }

    match /appeals/{appealID} {
      function newAppeal() {
        let data = incoming();
        return data.keys().hasOnly(['lessonID', 'groupID', 'studentID', 'comment', 'createdAt', 'status'])
          && data.studentID == request.auth.uid
          && appealID == data.lessonID + '_' + data.studentID
          && data.comment is string && data.comment.size() > 0
          && data.status == 'pending'
          && get(/databases/$(database)/documents/students/$(request.auth.uid)).data.groupID == data.groupID;
      }

      allow read: if signedIn();
      allow create: if signedIn() && newAppeal();
      function resolvedByHeadman() {
        let data = existing();
        let mark = /databases/$(database)/documents/attendance/$(appealID);
        let lesson = get(/databases/$(database)/documents/lessons/$(data.lessonID)).data;
        return data.status == 'pending' && changedOnly(['status', 'rejectionReason'])
          && (!('rejectionReason' in incoming()) || (incoming().status == 'rejected'
            && incoming().rejectionReason is string && incoming().rejectionReason.size() > 0
            && incoming().rejectionReason.size() <= 500))
          && data.groupID == lesson.groupID && isHeadmanOf(data.groupID)
          && appealID == data.lessonID + '_' + data.studentID
          && get(mark).data.status == 'appealed'
          && getAfter(mark).data.lessonID == data.lessonID
          && getAfter(mark).data.studentID == data.studentID
          && ((incoming().status == 'accepted' && getAfter(mark).data.status == 'present')
            || (incoming().status == 'rejected' && getAfter(mark).data.status == 'absent'));
      }
      allow update: if signedIn() && resolvedByHeadman();
      allow delete: if false;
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
