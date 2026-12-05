**Учёт студентов, преподавателей, предметов и выставленных оценок в учебном заведении**

[Обзор](#-обзор) · [ER-диаграмма](#-er-диаграмма) · [Таблицы](#-описание-таблиц) · [Связи](#-сводка-связей) · [Ограничения](#-ограничения-целостности) · [Требования](#-покрытие-требований)

</div>

---

## 📋 Содержание

- [Обзор](#-обзор)
- [ER-диаграмма](#-er-диаграмма)
- [Классификация таблиц](#-классификация-таблиц)
- [Нормализация](#-нормализация)
- [Соглашения об именовании](#-соглашения-об-именовании)
- [Описание таблиц](#-описание-таблиц)
- [Сводка связей](#-сводка-связей)
- [Ограничения целостности](#-ограничения-целостности)
- [Триггеры и процедуры](#-триггеры-и-процедуры)
- [Покрытие требований](#-покрытие-требований)

---

## 🎯 Обзор

База данных `university_db` обеспечивает:

- 📇 хранение персональной информации о студентах и преподавателях (ФИО, дата рождения, контакты);
- 👥 учёт учебных групп и истории членства студентов в группах по семестрам;
- 📚 учёт предметов с разделением по категориям (математические, гуманитарные, прочие);
- 🏫 фиксацию того, кто, какой предмет, какой группе и в каком периоде преподавал;
- 📝 хранение оценок с привязкой к студенту, преподаванию, типу аттестации и дате;
- 🔍 поддержку 14 аналитических и модификационных запросов.

### 📊 Статистика

| Показатель | Значение |
|:---|---:|
| Таблиц | **10** |
| Первичных ключей | **10** |
| Внешних ключей | **11** |
| Уникальных ограничений | **13** (+1 генерируемое) |
| CHECK-ограничений | **20+** |
| Триггеров | **6** |
| Хранимых процедур | **2** |
| Синтетических данных | 12 студентов · 6 преподавателей · 11 предметов · 42 назначения · 76 оценок |

---

## 🗂️ ER-диаграмма

```mermaid
erDiagram
    SUBJECT_CATEGORY ||--o{ SUBJECT : "классифицирует"
    SUBJECT ||--o{ TEACHING_ASSIGNMENT : "преподаётся в"
    TEACHER ||--o{ TEACHING_ASSIGNMENT : "ведёт"
    ACADEMIC_GROUP ||--o{ TEACHING_ASSIGNMENT : "для группы"
    ACADEMIC_PERIOD ||--o{ TEACHING_ASSIGNMENT : "в период"

    STUDENT ||--o{ STUDENT_GROUP_MEMBERSHIP : "числится"
    ACADEMIC_GROUP ||--o{ STUDENT_GROUP_MEMBERSHIP : "включает"
    ACADEMIC_PERIOD ||--o{ STUDENT_GROUP_MEMBERSHIP : "за период"

    STUDENT ||--o{ GRADE : "получает"
    TEACHING_ASSIGNMENT ||--o{ GRADE : "порождает"
    ASSESSMENT_TYPE ||--o{ GRADE : "тип"
```

---

## 🧩 Классификация таблиц

| Категория | Таблицы | Назначение |
|---|---|---|
| 📖 Справочники | `subject_category`, `assessment_type` | Неизменяемые/редко меняющиеся классификаторы |
| 🏛️ Основные сущности | `student`, `teacher`, `subject`, `academic_group`, `academic_period` | Независимые объекты предметной области |
| 🔗 Связующие/транзакционные | `student_group_membership`, `teaching_assignment`, `grade` | Реализуют связи M:N и фиксируют факты учебного процесса |

---

## 🔄 Нормализация

Схема приведена к **3НФ (фактически BCNF)**.

| Форма | Что обеспечено |
|---|---|
| **1НФ** | Все атрибуты атомарны; у каждой таблицы есть PK; повторяющиеся группы (оценки, телефоны) вынесены в отдельные таблицы/поля |
| **2НФ** | Составные ключи (`student_group_membership`) не имеют частичных зависимостей; в `teaching_assignment` неключевых атрибутов нет |
| **3НФ** | Нет транзитивных зависимостей: категория предмета — в `subject_category`, тип аттестации — в `assessment_type`, принадлежность к группе — в `student_group_membership`, а не в `student` |

Денормализации нет. Справочные значения вынесены в отдельные таблицы или ограничены CHECK-списками.

---

## 📐 Соглашения об именовании

| Элемент | Соглашение | Пример |
|---|---|---|
| Таблицы | `snake_case`, единственное число | `student`, `teaching_assignment` |
| Первичные ключи | `<сущность>_id` | `student_id`, `grade_id` |
| Внешние ключи | `<сущность>_id` (совпадает с PK родителя) | `teacher_id` в `teaching_assignment` |
| Ограничения | `pk_`, `uq_`, `fk_`, `chk_` + имя | `uq_grade`, `fk_ta_subject`, `chk_grade_value` |
| Триггеры | `trg_<таблица>_<bi\|bu>` | `trg_grade_bi` |
| Процедуры | глагол + объект | `deactivate_subject` |

---

## 🗄️ Описание таблиц

> [!NOTE]
> Все таблицы — InnoDB, `utf8mb4_unicode_ci`. Ниже для каждой указаны: атрибуты, PK, UNIQUE, FK, связи и бизнес-правила. Разверните нужную таблицу кликом.

<details>
<summary><b>📖 6.1. <code>subject_category</code> — категории предметов</b></summary>

**Назначение:** справочник категорий для запроса о математических/гуманитарных предметах.

| Атрибут | Тип | Ограничения | Описание |
|---|---|---|---|
| `category_id` | `SMALLINT` | PK, AUTO_INCREMENT | Идентификатор категории |
| `category_name` | `VARCHAR(50)` | NOT NULL, UNIQUE, CHECK (не пусто) | «Математический», «Гуманитарный», «Прочий» |

- **PK:** `category_id`
- **UNIQUE:** `category_name`
- **FK:** нет
- **Связи:** 1:N с `subject`

</details>

<details>
<summary><b>📖 6.2. <code>assessment_type</code> — типы аттестации</b></summary>

**Назначение:** справочник типов контроля; флаг `is_exam` позволяет отличать экзамены (для запроса «все экзамены на 5»).

| Атрибут | Тип | Ограничения | Описание |
|---|---|---|---|
| `assessment_type_id` | `SMALLINT` | PK, AUTO_INCREMENT | Идентификатор типа |
| `name` | `VARCHAR(50)` | NOT NULL, UNIQUE, CHECK (не пусто) | «Экзамен», «Зачёт», «Контрольная» |
| `is_exam` | `BOOLEAN` | NOT NULL, DEFAULT FALSE | Признак экзамена |

- **PK:** `assessment_type_id`
- **UNIQUE:** `name`
- **FK:** нет
- **Связи:** 1:N с `grade`

</details>

<details>
<summary><b>🏛️ 6.3. <code>subject</code> — предметы</b></summary>

**Назначение:** учебные дисциплины с категорией и флагом активности (мягкое удаление).

| Атрибут | Тип | Ограничения | Описание |
|---|---|---|---|
| `subject_id` | `INT` | PK, AUTO_INCREMENT | Идентификатор предмета |
| `subject_name` | `VARCHAR(150)` | NOT NULL, UNIQUE, CHECK (не пусто) | Название предмета |
| `category_id` | `SMALLINT` | NOT NULL, FK → `subject_category` | Категория |
| `is_active` | `BOOLEAN` | NOT NULL, DEFAULT TRUE | Признак «преподаётся» (мягкое удаление) |

- **PK:** `subject_id`
- **UNIQUE:** `subject_name`
- **FK:** `category_id → subject_category.category_id` (ON DELETE RESTRICT, ON UPDATE CASCADE)
- **Связи:** N:1 с `subject_category`; 1:N с `teaching_assignment`
- **Бизнес-правило:** физическое удаление запрещено при наличии назначений; используется мягкое удаление через `is_active = FALSE`.

</details>

<details>
<summary><b>🏛️ 6.4. <code>academic_group</code> — учебные группы</b></summary>

**Назначение:** группы студентов; используется для запроса о «лучших группах».

| Атрибут | Тип | Ограничения | Описание |
|---|---|---|---|
| `group_id` | `INT` | PK, AUTO_INCREMENT | Идентификатор группы |
| `group_name` | `VARCHAR(50)` | NOT NULL, UNIQUE, CHECK (не пусто) | Название группы (например, «ИУ7-31Б») |
| `program` | `VARCHAR(150)` | NULL | Образовательная программа |
| `faculty` | `VARCHAR(150)` | NULL | Факультет |

- **PK:** `group_id`
- **UNIQUE:** `group_name`
- **FK:** нет
- **Связи:** 1:N с `student_group_membership`, 1:N с `teaching_assignment`

</details>

<details>
<summary><b>🏛️ 6.5. <code>student</code> — студенты</b></summary>

**Назначение:** персональные данные студентов, текущий статус обучения.

| Атрибут | Тип | Ограничения | Описание |
|---|---|---|---|
| `student_id` | `INT` | PK, AUTO_INCREMENT | Идентификатор |
| `full_name` | `VARCHAR(200)` | NOT NULL, CHECK (не пусто) | ФИО |
| `birth_date` | `DATE` | NOT NULL, CHECK (1900–2100) + триггер «не в будущем» | Дата рождения |
| `email` | `VARCHAR(150)` | NOT NULL, UNIQUE, CHECK (regex), нормализуется триггером | Email |
| `phone` | `VARCHAR(30)` | NULL, CHECK (regex) | Телефон |
| `enrollment_year` | `SMALLINT` | NOT NULL, CHECK (2000–2100) + триггер «не в будущем» | Год поступления |
| `status` | `VARCHAR(20)` | NOT NULL, DEFAULT 'active', CHECK (допустимые) | `active`, `expelled`, `graduated`, `academic_leave` |

- **PK:** `student_id`
- **UNIQUE:** `email`
- **FK:** нет
- **Связи:** 1:N с `student_group_membership`, 1:N с `grade`
- **Бизнес-правило:** удаление запрещено при наличии оценок (`fk_grade_student ON DELETE RESTRICT`); статус меняется на `expelled`.

</details>

<details>
<summary><b>🏛️ 6.6. <code>teacher</code> — преподаватели</b></summary>

**Назначение:** персональные данные преподавателей и кафедра.

| Атрибут | Тип | Ограничения | Описание |
|---|---|---|---|
| `teacher_id` | `INT` | PK, AUTO_INCREMENT | Идентификатор |
| `full_name` | `VARCHAR(200)` | NOT NULL, CHECK (не пусто) | ФИО |
| `birth_date` | `DATE` | NOT NULL, CHECK (диапазон) + триггер | Дата рождения |
| `email` | `VARCHAR(150)` | NOT NULL, UNIQUE, CHECK (regex) | Email (для запроса обновления) |
| `phone` | `VARCHAR(30)` | NULL, CHECK (regex) | Телефон |
| `department` | `VARCHAR(150)` | NULL | Кафедра |
| `status` | `VARCHAR(20)` | NOT NULL, DEFAULT 'active', CHECK (допустимые) | `active`, `retired`, `dismissed` |

- **PK:** `teacher_id`
- **UNIQUE:** `email`
- **FK:** нет
- **Связи:** 1:N с `teaching_assignment`
- **Бизнес-правило:** удаление запрещено при наличии назначений (`fk_ta_teacher ON DELETE RESTRICT`).

</details>

<details>
<summary><b>🏛️ 6.7. <code>academic_period</code> — учебные периоды</b></summary>

**Назначение:** учебный год + семестр; временная привязка преподавания и членства в группах.

| Атрибут | Тип | Ограничения | Описание |
|---|---|---|---|
| `period_id` | `INT` | PK, AUTO_INCREMENT | Идентификатор |
| `academic_year` | `SMALLINT` | NOT NULL, CHECK (2000–2100) | Учебный год (например, 2026 = 2026/27) |
| `semester_number` | `SMALLINT` | NOT NULL, CHECK (1 или 2) | Номер семестра |
| `start_date` | `DATE` | NOT NULL | Начало периода |
| `end_date` | `DATE` | NOT NULL, CHECK (`end_date > start_date`) | Конец периода |
| `is_current` | `BOOLEAN` | NOT NULL, DEFAULT FALSE | Текущий семестр |
| `current_flag` | `TINYINT` | GENERATED STORED, UNIQUE | Техническое поле (`1` при `is_current=TRUE`, иначе `NULL`) |

- **PK:** `period_id`
- **UNIQUE:** `(academic_year, semester_number)`; `current_flag`
- **FK:** нет
- **Связи:** 1:N с `student_group_membership`, 1:N с `teaching_assignment`

> [!IMPORTANT]
> Текущим может быть только **один** период. Это гарантируется генерируемым столбцом `current_flag` и `UNIQUE` по нему — эмуляция частичного индекса, недоступного в MySQL.

</details>

<details>
<summary><b>🔗 6.8. <code>student_group_membership</code> — членство в группе</b></summary>

**Назначение:** связь M:N между студентом и группой с привязкой к периоду; позволяет вести историю переводов.

| Атрибут | Тип | Ограничения | Описание |
|---|---|---|---|
| `student_id` | `INT` | PK (составной), FK → `student` | Студент |
| `group_id` | `INT` | PK (составной), FK → `academic_group` | Группа |
| `period_id` | `INT` | PK (составной), FK → `academic_period` | Период |

- **PK:** `(student_id, group_id, period_id)`
- **FK:**
  - `student_id → student.student_id` (ON DELETE **CASCADE**, ON UPDATE CASCADE)
  - `group_id → academic_group.group_id` (ON DELETE RESTRICT)
  - `period_id → academic_period.period_id` (ON DELETE RESTRICT)
- **Связи:** N:1 с `student`, N:1 с `academic_group`, N:1 с `academic_period`
- **Логика CASCADE:** удаление студента логически уничтожает факт его членства; удаление группы/периода с историей запрещено.

</details>

<details>
<summary><b>🔗 6.9. <code>teaching_assignment</code> — назначения преподавания</b></summary>

**Назначение:** центральная связующая сущность: **кто** (преподаватель), **какой предмет**, **какой группе**, **в каком периоде** преподаёт. Именно через неё оценка привязывается к предмету и преподавателю.

| Атрибут | Тип | Ограничения | Описание |
|---|---|---|---|
| `teaching_id` | `INT` | PK, AUTO_INCREMENT | Идентификатор назначения |
| `teacher_id` | `INT` | NOT NULL, FK → `teacher` | Преподаватель |
| `subject_id` | `INT` | NOT NULL, FK → `subject` | Предмет |
| `group_id` | `INT` | NOT NULL, FK → `academic_group` | Группа |
| `period_id` | `INT` | NOT NULL, FK → `academic_period` | Период |

- **PK:** `teaching_id`
- **UNIQUE:** `(teacher_id, subject_id, group_id, period_id)` — одно назначение не дублируется
- **FK:**
  - `teacher_id → teacher.teacher_id` (RESTRICT)
  - `subject_id → subject.subject_id` (RESTRICT) — защита от удаления предмета с зависимостями
  - `group_id → academic_group.group_id` (RESTRICT)
  - `period_id → academic_period.period_id` (RESTRICT)
- **Связи:** N:1 с `teacher`, `subject`, `academic_group`, `academic_period`; 1:N с `grade`

</details>

<details>
<summary><b>🔗 6.10. <code>grade</code> — оценки</b></summary>

**Назначение:** факты выставления оценок с привязкой к студенту, преподаванию, типу аттестации и дате.

| Атрибут | Тип | Ограничения | Описание |
|---|---|---|---|
| `grade_id` | `BIGINT` | PK, AUTO_INCREMENT | Идентификатор |
| `student_id` | `INT` | NOT NULL, FK → `student` | Кому выставлена |
| `teaching_id` | `INT` | NOT NULL, FK → `teaching_assignment` | В рамках какого преподавания |
| `assessment_type_id` | `SMALLINT` | NOT NULL, FK → `assessment_type` | Тип аттестации |
| `grade_value` | `TINYINT` | NOT NULL, CHECK (1–5) | Значение оценки |
| `grade_date` | `DATE` | NOT NULL, CHECK + триггер | Дата выставления |
| `comment` | `TEXT` | NULL | Комментарий |

- **PK:** `grade_id`
- **UNIQUE:** `(student_id, teaching_id, assessment_type_id, grade_date)` — запрет повторной оценки того же типа в тот же день
- **FK:**
  - `student_id → student.student_id` (RESTRICT)
  - `teaching_id → teaching_assignment.teaching_id` (RESTRICT)
  - `assessment_type_id → assessment_type.assessment_type_id` (RESTRICT)
- **Связи:** N:1 с `student`, `teaching_assignment`, `assessment_type`

> [!WARNING]
> Триггер `trg_grade_bi`/`bu` проверяет три условия: `grade_date` не в будущем; `grade_date` внутри `[period.start_date, period.end_date]`; студент числится в группе этого преподавания в этом периоде. Нарушение → `SIGNAL SQLSTATE '45000'`.

</details>

---

## 🔗 Сводка связей

### Кардинальность и ссылочные действия

| Родитель | Дочерняя | Кардинальность | FK | ON DELETE | ON UPDATE |
|---|---|:---:|---|---|---|
| `subject_category` | `subject` | 1:N | `category_id` | RESTRICT | CASCADE |
| `student` | `student_group_membership` | 1:N | `student_id` | **CASCADE** | CASCADE |
| `academic_group` | `student_group_membership` | 1:N | `group_id` | RESTRICT | CASCADE |
| `academic_period` | `student_group_membership` | 1:N | `period_id` | RESTRICT | CASCADE |
| `teacher` | `teaching_assignment` | 1:N | `teacher_id` | RESTRICT | CASCADE |
| `subject` | `teaching_assignment` | 1:N | `subject_id` | RESTRICT | CASCADE |
| `academic_group` | `teaching_assignment` | 1:N | `group_id` | RESTRICT | CASCADE |
| `academic_period` | `teaching_assignment` | 1:N | `period_id` | RESTRICT | CASCADE |
| `student` | `grade` | 1:N | `student_id` | RESTRICT | CASCADE |
| `teaching_assignment` | `grade` | 1:N | `teaching_id` | RESTRICT | CASCADE |
| `assessment_type` | `grade` | 1:N | `assessment_type_id` | RESTRICT | CASCADE |

### Логика выбора действий

- **`RESTRICT`** защищает историю: нельзя удалить предмет/преподавателя/студента с зависимыми данными.
- **`CASCADE`** применяется только к членству в группе при удалении студента — единственное место, где каскад логически оправдан.

---

## 🔒 Ограничения целостности

### Ограничения на атрибуты

| Таблица | Ограничение | Что защищает |
|---|---|---|
| `grade` | `chk_grade_value` (1–5) | Оценка в допустимом диапазоне |
| `grade` | `chk_grade_date` + триггер | Дата не в будущем и внутри периода |
| `student` | `chk_student_email` (regex) | Формат email |
| `student` | `chk_student_phone` (regex) | Формат телефона |
| `student` | `chk_student_birth` + триггер | Дата рождения не в будущем |
| `student` | `chk_student_enroll` + триггер | Год поступления не в будущем |
| `student` | `chk_student_status` | Допустимые статусы |
| `teacher` | `chk_teacher_*` | Email, телефон, дата, статус |
| `academic_period` | `chk_ap_year`, `chk_ap_semester`, `chk_ap_dates` | Год, семестр, порядок дат |

### Механизмы против дублирования и некорректного ввода

| Механизм | Объект | Что предотвращает |
|---|---|---|
| `UNIQUE (email)` | `student`, `teacher` | Два пользователя с одним email |
| `UNIQUE (subject_name)` | `subject` | Дубли предметов |
| `UNIQUE (group_name)` | `academic_group` | Дубли групп |
| `UNIQUE (academic_year, semester_number)` | `academic_period` | Два периода «2026/27, семестр 1» |
| `UNIQUE (current_flag)` | `academic_period` | Больше одного «текущего» периода |
| `PRIMARY KEY (student_id, group_id, period_id)` | `student_group_membership` | Дубли членства в одном периоде |
| `UNIQUE (teacher_id, subject_id, group_id, period_id)` | `teaching_assignment` | Дубли назначения |
| `UNIQUE (student_id, teaching_id, assessment_type_id, grade_date)` | `grade` | Повторная оценка того же типа в тот же день |
| Триггеры `trg_student_bi/bu`, `trg_teacher_bi/bu` | Email | Регистрозависимые дубли (`Ivanov@` vs `ivanov@`) |
| Триггеры `trg_grade_bi/bu` | `grade` | Оценка вне периода, студент не в группе |

---

## ⚙️ Триггеры и процедуры

| Объект | Тип | Событие | Назначение |
|---|---|---|---|
| `trg_student_bi`, `trg_student_bu` | Триггер | BEFORE INSERT/UPDATE `student` | Нормализация email, проверка дат |
| `trg_teacher_bi`, `trg_teacher_bu` | Триггер | BEFORE INSERT/UPDATE `teacher` | Нормализация email, проверка даты |
| `trg_grade_bi`, `trg_grade_bu` | Триггер | BEFORE INSERT/UPDATE `grade` | Проверка даты, периода, членства в группе |
| `deactivate_subject(p_subject_id)` | Процедура | CALL | Мягкое удаление предмета (`is_active = FALSE`) |
| `delete_or_deactivate_subject(p_subject_id)` | Процедура | CALL | Три сценария: физическое удаление / удаление назначений / мягкое удаление |

---

## ✅ Покрытие требований

### Соответствие критериям оценивания

| № | Требование | Баллы | Реализация |
|:---:|---|:---:|---|
| 1 | Таблицы и атрибуты | 13 | 10 таблиц, полный набор атрибутов |
| 2 | Нормализация | 5 | 3НФ/BCNF |
| 3 | PK/FK | 6 | 10 PK, 11 FK |
| 4 | Реальные зависимости | 4 | Оценка в рамках преподавания; преподаватель–предмет–группа–период |
| 5 | Ограничения атрибутов | 3 | 20+ CHECK, NOT NULL, DEFAULT |
| 6 | Защита от дублей/ошибок | 3 | UNIQUE, частичный уникальный индекс, триггеры |
| 7 | Запросы | 42 | 10 выборок + 4 модификации |
| 8 | Документация | 4 | Этот документ |

### Карта покрытия запросов

| Запрос | Таблицы, задействованные в выборке |
|---|---|
| A1. Студенты по предмету | `grade`, `teaching_assignment`, `student`, `academic_group` |
| A2. Предметы преподавателя | `teaching_assignment`, `subject`, `subject_category`, `academic_period`, `academic_group` |
| A3. Средний балл студента | `student`, `grade`, `teaching_assignment` |
| A4. Рейтинг преподавателей | `teacher`, `teaching_assignment`, `grade` |
| A5. >3 предметов за год | `teacher`, `teaching_assignment`, `academic_period` |
| A6. Матем >4, гум <3 | `student`, `grade`, `teaching_assignment`, `subject`, `subject_category` |
| A7. Больше двоек в текущем | `grade`, `teaching_assignment`, `subject`, `academic_period` |
| A8. Все экзамены на 5 | `grade`, `assessment_type`, `student`, `teaching_assignment`, `subject`, `teacher` |
| A9. Изменение по годам | `student`, `grade`, `teaching_assignment`, `academic_period` |
| A10. Лучшие группы | `grade`, `teaching_assignment`, `academic_group`, `subject`, `subject_category` |
| B1. Вставка студента | `student` |
| B2. Обновление контактов | `teacher` |
| B3. Удаление предмета | `subject`, `teaching_assignment`, `grade` |
| B4. Вставка оценки | `grade`, `student_group_membership`, `teaching_assignment`, `academic_period` |

---

<div align="center">

**[⬆ Наверх](#-база-данных-university_db)**

<sub>Документ подготовлен в рамках выполнения задания по проектированию базы данных учебного заведения.</sub>

</div>
