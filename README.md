# MinecraftUI — UI-библиотека для Roblox-экзекуторов в стиле Minecraft Launcher

Однофайловая клиентская библиотека интерфейса (`MinecraftUI.lua`) + полный демо-пример (`Example.lua`).
Внешний вид повторяет тёмную тему Minecraft Launcher (референс — `gui_preview.webp`): графитовые панели, боковое меню с иконками, пиксельные заголовки и кнопки, зелёный акцент.

Все шрифты и иконки **встроены в `MinecraftUI.lua`** (base64 PNG-атласы). При первом запуске они автоматически записываются в рабочую папку экзекутора (`MinecraftUI/font.png` и `MinecraftUI/icons.png`) и подключаются через `getcustomasset`. Никаких внешних скачиваний и ссылок в рантайме не требуется.

---

## Содержание

- [Файлы](#файлы)
- [Быстрый старт](#быстрый-старт)
- [Как запустить Example.lua](#как-запустить-examplelua)
- [Возможности](#возможности)
- [API](#api)
  - [Library:CreateWindow](#librarycreatewindow)
  - [Методы Window](#методы-window)
  - [Вкладки и секции](#вкладки-и-секции)
  - [Элементы](#элементы)
  - [Плавающие кнопки](#плавающие-кнопки)
  - [Уведомления](#уведомления)
- [Тема](#тема)
- [Иконки](#иконки)
- [Управление](#управление)
- [Шрифты и чёткость](#шрифты-и-чёткость)
- [Как это устроено](#как-это-устроено)
- [Решение проблем](#решение-проблем)
- [Ограничения](#ограничения)

---

## Файлы

| Файл | Назначение |
|---|---|
| `MinecraftUI.lua` | Сама библиотека. Возвращает таблицу `Library`. Внутри — код UI, атлас пиксельного шрифта и атлас иконок. |
| `Example.lua` | Демо-окно с 4 вкладками (`Main`, `Combat`, `Visuals`, `Settings`) и 3 плавающими кнопками на экране, где показан **каждый** элемент и его методы. |
| `README.md` | Документация (на русском). |

Репозиторий: `https://github.com/sjskgskgslhz/Minecraft` (публичный).

---

## Быстрый старт

1. Скачай `MinecraftUI.lua` и положи его в рабочую папку твоего экзекутора (туда, откуда работает `readfile`/`writefile`). Например, рядом с другими скриптами в `workspace/`.
2. Выполни в экзекуторе:

```lua
local Library = loadstring(readfile("MinecraftUI.lua"))()

local Window = Library:CreateWindow({
    Title = "MINECRAFT HUB",
    Subtitle = "v1.0 - Executor Edition",
    Icon = "iso_grass_block",
    ToggleKey = Enum.KeyCode.RightShift,
})

local Tab = Window:CreateTab({
    Name = "Main",
    Icon = "iso_grass_block",
    Title = "MAIN",
    Description = "Dashboard and quick actions",
})

local Section = Tab:CreateSection("ACTIONS")

Section:CreateButton({
    Name = "PLAY",
    Desc = "Primary action",
    Style = "primary",
    Icon = "emerald",
    Tooltip = "Launches the game.",
    Callback = function()
        Window:Notify({
            Title = "Launching",
            Content = "Joining the selected server...",
            Type = "success",
        })
    end,
})

Section:CreateToggle({
    Name = "Auto Join Server",
    Default = true,
    Callback = function(enabled)
        print("Auto Join:", enabled)
    end,
})
```

При первом `CreateWindow` библиотека создаст в рабочей папке экзекутора каталог `MinecraftUI/` с файлами `font.png` и `icons.png`. Это нормально: они нужны для `getcustomasset`.

---

## Как запустить Example.lua

Положи **оба** файла (`MinecraftUI.lua` и `Example.lua`) в рабочую папку экзекутора и выполни:

```lua
loadstring(readfile("Example.lua"))()
```

`Example.lua` сам ищет `MinecraftUI.lua` по путям `MinecraftUI.lua`, `roblox-ui/MinecraftUI.lua`, `Minecraft/MinecraftUI.lua`. Если не находит — скачивает его с публичного GitHub RAW (`game:HttpGet`).

Также пример можно запустить одной строкой прямо с GitHub RAW (репозиторий публичный):

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/sjskgskgslhz/Minecraft/refs/heads/main/Example.lua"))()
```

Что показывает пример:

- **Main** — параграфы, `PLAY` (primary-кнопка), кнопки с иконками/описанием, отключённая кнопка, `SetEnabled`/`SetText`/`GetText`, все типы уведомлений (success/info/warning/error + «липкое»), переключатели, слайдеры с дробными значениями и суффиксами.
- **Combat** — переключатели, слайдер, одиночный и мульти-дропдауны, кейбинды, два color picker'а, разделитель, параграф, статусные параграф и лейбл, обновляемые из колбэков.
- **Visuals** — переключатели, слайдеры, дропдауны, color picker'ы, лейблы с иконкой и без, разделители, статус.
- **Settings** — текстовые поля (обычные, placeholder, числовое), кейбинды, слайдер, дропдауны, переключатели, color picker, кнопки `Set()`/`Get()`, `Minimize`, `SetVisible(false)`, `Destroy`, тултипы, раздел About.
- **Плавающие кнопки** — `PLAY` (пиксельный текст, `primary`, перетаскиваемая), `compass` (только иконка, закреплённая, с правым кликом) и `INFO` (иконка + текст, перетаскиваемая): показаны позиция, размер, стиль, тултипы и колбэки.

---

## Возможности

- Тёмная тема в стиле Minecraft Launcher (`gui_preview.webp`).
- Окно 760×480 с адаптивным масштабированием под любой экран (`UIScale`): размер окна автоматически подстраивается под `ViewportSize`, чтобы оно целиком помещалось на экране с отступами. Перетаскивание за заголовок свободное в любом направлении в пределах экрана; свёрнутая полоска двигается только влево/вправо. Закрытие и горячая клавиша показа/скрытия.
- Боковое меню с вкладками: изометрические блоки 32×32, активная вкладка подсвечивается фоном, зелёной полосой и анимацией. Количество вкладок не ограничено: если они не помещаются по высоте, сайдбар полностью прокручивается без отскока. Страницы вкладок также прокручиваются до конца без отскока (`ElasticBehavior = Never`), `CanvasSize` учитывает `UIScale`.
- Плавающие кнопки на экране (`Window:CreateFloatingButton`): пиксельный текст в стиле заголовков и/или иконка библиотеки, настраиваемые позиция, размер, стиль, прозрачность, отступы, перетаскивание мышью/тачем, колбэки клика/правого клика/перетаскивания и тултипы.
- Пиксельная типографика (шрифт Minecrafter из `font-for-title.zip`) для заголовков, кнопок, секций и заголовков уведомлений; обычный sans-serif (BuilderSans, при отсутствии — Gotham) для основного текста.
- Все заявленные элементы: вкладки, секции, кнопки, переключатели, слайдеры, дропдауны (одиночные и множественные), текстовые поля, кейбинды, color picker (HSV-квадрат, радужная полоса тона, HEX, R/G/B, 20 пресетов), параграфы, лейблы, разделители, уведомления и всплывающие подсказки (tooltips).
- Плавные и быстрые анимации на `TweenService`: наведение/нажатие, вспышка клика, переключение тумблера, раскрытие дропдаунов и color picker'а, появление вкладок, уведомления, сворачивание/разворачивание окна, intro-масштаб.
- Уведомления складываются стопкой справа снизу, имеют цветную полосу типа, иконку, пиксельный заголовок, переносимый текст, кнопку закрытия и полосу таймера. Максимум 4 одновременно (самое старое закрывается автоматически). На маленьких экранах стопка уведомлений автоматически масштабируется, чтобы не выходить за экран.
- Tooltips следуют за мышью, ограничиваются шириной экрана, не выходят за края и скрываются при клике/уходе курсора.
- Все колбэки обёрнуты в `pcall`; ошибка в колбэке не ломает интерфейс, а выводится через `warn("[MinecraftUI] callback error: ...")`.
- Безопасные фолбэки: если экзекутор не поддерживает `writefile`/`getcustomasset`, интерфейс всё равно создастся — текст переключится на встроенные шрифты Roblox, иконки скрываются, ошибок нет.

---

## API

### Library:CreateWindow

```lua
local Window = Library:CreateWindow(options)
```

| Поле | Тип | По умолчанию | Описание |
|---|---|---|---|
| `Title` | string | `"MINECRAFT UI"` | Текст в заголовке окна (рисуется пиксельным шрифтом; ASCII). |
| `Subtitle` | string | — | Необязательная подпись справа от заголовка (sans). Скрывается при сворачивании. |
| `Icon` | string | `"iso_grass_block"` | Имя иконки 32×32 для заголовка окна. |
| `Width` | number | `760` | Ширина окна (дизайнерские пиксели до масштабирования). |
| `Height` | number | `480` | Высота окна. |
| `ToggleKey` | Enum.KeyCode / false | `Enum.KeyCode.RightShift` | Клавиша показа/скрытия окна. `false` — отключить. |
| `Theme` | table | — | Переопределение цветов темы (см. раздел [Тема](#тема)). |

Если в том же родителе уже есть окно `MinecraftUI`, старое уничтожается перед созданием нового.

### Методы Window

| Метод | Описание |
|---|---|
| `Window:CreateTab(options)` | Создаёт вкладку и возвращает объект `Tab`. Первая созданная вкладка выбирается автоматически. |
| `Window:SelectTab(tab)` | Программно переключает вкладку (с анимацией слайда). |
| `Window:Notify(options)` | Показывает уведомление. Возвращает `{ Dismiss = function, Frame = card }`. |
| `Window:SetVisible(bool)` | Показать/скрыть всё окно (включая уведомления). |
| `Window:Toggle()` | Инвертирует видимость окна. |
| `Window:Minimize(state)` | `Window:Minimize()` — переключить сворачивание; `true`/`false` — свернуть/развернуть принудительно. |
| `Window:CreateFloatingButton(options)` | Создаёт плавающую кнопку на экране поверх окна и возвращает объект кнопки (см. [Плавающие кнопки](#плавающие-кнопки)). `AddFloatingButton` — псевдоним. |
| `Window:Destroy()` | Отключает все соединения и уничтожает `ScreenGui` (включая плавающие кнопки). |

Окно перетаскивается за заголовок (мышь/тач) в любом направлении, но всегда остаётся целиком внутри экрана с небольшим отступом. В свёрнутом виде окно двигается только влево/вправо, а вертикальная позиция фиксируется. При изменении размера вьюпорта (`ViewportSize`) масштаб и позиция пересчитываются автоматически, поэтому окно не выходит за пределы экрана.

### Вкладки и секции

```lua
local Tab = Window:CreateTab({
    Name = "Main",                        -- имя в сайдбаре (sans)
    Icon = "iso_grass_block",             -- иконка 32×32 (рекомендуются iso_*)
    Title = "MAIN",                       -- заголовок в шапке контента (пиксельный, scale 2)
    Description = "Dashboard and actions",-- подпись справа в шапке
    Tooltip = "Main dashboard",           -- подсказка при наведении на вкладку (необяз.)
})

local Section = Tab:CreateSection("ACTIONS", "Подсказка для заголовка секции") -- второй аргумент необязателен
```

- `Tab` и `Section` имеют одинаковый набор методов создания элементов:
  `CreateButton`, `CreateToggle`, `CreateSlider`, `CreateDropdown`, `CreateTextbox`, `CreateKeybind`, `CreateColorPicker`, `CreateParagraph`, `CreateLabel`, `CreateDivider`.
- Элементы добавляются в конец текущей страницы вкладки (общий `ScrollingFrame` с `UIListLayout`). Секция — это просто заголовок с зелёной полосой; она не создаёт отдельный контейнер, поэтому порядок элементов соответствует порядку вызовов.
- `Section:Destroy()` уничтожает заголовок секции и все элементы, созданные через этот объект `Section`.
- Контент вкладки прокручивается до самого конца без упругого «отскока» (`ElasticBehavior = Never`), позиция скролла сохраняется при переключении вкладок. `CanvasSize` пересчитывается по `UIListLayout.AbsoluteContentSize` с поправкой на `UIScale` при изменении контента и окна.
- Вкладок может быть сколько угодно (не только 4): список в сайдбаре — вертикальный `ScrollingFrame` с `ElasticBehavior = Never`; когда вкладки перестают помещаться по высоте, он полностью прокручивается. `CanvasSize` синхронизируется с `UIListLayout.AbsoluteContentSize` (с делением на текущий `UIScale`) по сигналу изменения и при изменении размера экрана.
- У всех элементов есть метод `Destroy()`, у большинства — `Set()`/`Get()`.

### Элементы

Во всех элементах ниже параметр `Tooltip` (синоним `Tip`) добавляет всплывающую подсказку при наведении.

#### CreateButton

```lua
local btn = Tab:CreateButton({
    Name = "PLAY",
    Desc = "Primary action",     -- подпись справа (sans, обрезается по краю)
    Icon = "emerald",            -- иконка 16×16 (pack-иконки)
    Style = "primary",           -- "primary" — зелёная акцентная кнопка; иначе обычная
    Disabled = false,            -- необязательно
    Tooltip = "Launches the game.",
    Callback = function() end,
})
```

| Метод | Описание |
|---|---|
| `btn:SetEnabled(bool)` | Включить/выключить кнопку (визуально и функционально). |
| `btn:SetText(text)` | Изменить надпись (пиксельный шрифт). |
| `btn:GetText()` | Текущая надпись. |
| `btn:Destroy()` | Удалить строку. |

#### CreateToggle

```lua
local toggle = Tab:CreateToggle({
    Name = "Auto Join Server",
    Default = true,
    Callback = function(enabled) end, -- enabled: boolean
})
```

`toggle:Set(bool)` — установить без вызова колбэка. `toggle:Get()` — текущее состояние. `toggle:Destroy()`.

#### CreateSlider

```lua
local slider = Tab:CreateSlider({
    Name = "Camera Sensitivity",
    Min = 0.1, Max = 2, Default = 1,
    Step = 0.05,        -- шаг (необязательно)
    Decimals = 2,       -- знаков после запятой (по умолчанию 0)
    Suffix = "x",       -- суффикс значения (необязательно)
    Callback = function(value) end, -- value: number
})
```

Перетаскивание мышью или тачем по строке/полосе. `slider:Set(number)` (без колбэка), `slider:Get()`, `slider:Destroy()`.

#### CreateDropdown

```lua
local single = Tab:CreateDropdown({
    Name = "Target Priority",
    Options = { "Nearest", "Lowest Health", "Random", "Crosshair" },
    Default = "Nearest",
    Callback = function(value) end, -- value: string
})

local multi = Tab:CreateDropdown({
    Name = "Weapons Used",
    Multi = true,
    Options = { "Sword", "Axe", "Fists", "Bow", "Potion" },
    Default = { "Sword", "Axe" },
    MaxHeight = 176,       -- максимальная высота списка (скролл при превышении)
    Callback = function(values) end, -- values: table (массив выбранных строк)
})
```

- `Options` может быть массивом строк или словарём `{ Sword = true, Axe = true }` (ключи с truthy-значением сортируются).
- Одиночный дропдаун закрывается после выбора (можно оставить открытым через `KeepOpen = true`).
- Мульти-дропдаун остаётся открытым после клика по пункту; повторный клик снимает галочку.
- Методы: `Set(value)` (для Multi — таблица-массив или одиночное значение; без колбэка), `Get()` (строка или таблица-массив, для Multi), `Open()`, `Close()`, `Destroy()`.

#### CreateTextbox

```lua
local box = Tab:CreateTextbox({
    Name = "Player Name",
    Default = "Steve",
    Placeholder = "Enter username",
    Numeric = false,         -- true: при подтверждении оставить только цифры, точку и минус
    Callback = function(text) end, -- вызывается при FocusLost, если текст изменился
})
```

`ReturnPressed` снимает фокус (однострочный режим). `box:Set(text)` — установить текст без вызова колбэка, `box:Get()` — текущий текст, `box:Destroy()`.

#### CreateKeybind

```lua
local bind = Tab:CreateKeybind({
    Name = "Aim Assist Key",
    Default = Enum.KeyCode.Q,   -- nil или false — изначально "None"
    Callback = function(key) end, -- key: Enum.KeyCode или nil
})
```

Клик по строке включает режим прослушивания («Press a key...»). Нажатие клавиши назначает бинд, `Escape` отменяет прослушивание, `Backspace`/`Delete` очищают бинд (`nil`). Методы: `Set(keyCode)`, `Get()`, `Destroy()`.

#### CreateColorPicker

```lua
local picker = Tab:CreateColorPicker({
    Name = "Tracer Color",
    Default = Color3.fromRGB(146, 214, 110),
    Callback = function(color) end, -- color: Color3
})
```

Раскрывающаяся панель: поле насыщенности/яркости (SV) с перетаскиванием, вертикальная радужная полоса тона, поле HEX (`#RRGGBB`), три поля R/G/B (0–255), 20 цветовых пресетов и большая строка предпросмотра. Методы: `Set(color)` (без колбэка), `Get()`, `Open()`, `Close()`, `Destroy()`.

#### CreateParagraph

```lua
local p = Tab:CreateParagraph({
    Title = "Last action",                 -- необязательный жирный заголовок
    Content = "Nothing happened yet.",     -- переносимый текст (sans 13)
    -- также можно передать просто строку: Tab:CreateParagraph("Текст")
    TextSize = 13, Color = nil, Background = nil, Tooltip = nil,
})
```

Высота строки рассчитывается через `TextService:GetTextSize` с учётом переноса. Методы: `SetContent(text)` (синоним `SetText`), `SetTitle(text)`, `Destroy()`.

#### CreateLabel

```lua
local label = Tab:CreateLabel({
    Text = "HUD Overlay: Active",
    Icon = "map_filled",   -- иконка 16×16 (необязательно)
    TextSize = 14, Bold = false, Color = nil, Background = nil, Tooltip = nil,
})
-- или: Tab:CreateLabel("Простой текст")
```

Методы: `SetText(text)`, `Destroy()`.

#### CreateDivider

```lua
Tab:CreateDivider() -- тонкая горизонтальная линия; возвращает объект с :Destroy()
```

### Плавающие кнопки

```lua
local play = Window:CreateFloatingButton({
    Id = "QuickPlay",                     -- имя Frame (необязательно)
    Text = "PLAY",                        -- текст пиксельным шрифтом (как заголовки)
    Icon = "emerald",                     -- и/или иконка библиотеки
    Position = UDim2.new(1, -24, 0, 24),  -- позиция на экране (UDim2/Vector2/table/number)
    AnchorPoint = Vector2.new(1, 0),      -- точка привязки (необязательно)
    Size = UDim2.fromOffset(132, 52),     -- или число (квадрат), или Width/Height
    Style = "primary",                    -- "default" | "primary" | "danger"
    Draggable = true,                     -- перетаскивание мышью/тачем (Movable — синоним)
    Tooltip = "Quick actions",
    Callback = function(button) end,      -- клик; button — объект кнопки
    OnRightClick = function(button) end,  -- правый клик (необязательно)
    OnDragStart = function(button, pos) end,
    OnMoved = function(button, pos) end,
    OnDragEnd = function(button, pos) end,
})

play.Frame -- сам TextButton (для прямого доступа)
```

Кнопка создаётся как дочерний элемент `ScreenGui` окна (а не внутри `root`), с `ZIndex = 60` — поверх окна и уведомлений, под тултипом (`100`). Она остаётся на экране при сворачивании окна, скрывается вместе со всем UI при `Window:SetVisible(false)` и уничтожается при `Window:Destroy()`.

| Параметр | Тип | По умолчанию | Описание |
|---|---|---|---|
| `Text` / `Name` | string | `"BUTTON"` (если нет `Icon`) | Надпись; рендерится пиксельным шрифтом, не-ASCII автоматически уходит в sans-фолбэк. |
| `Icon` | string | — | Имя иконки библиотеки (см. [Иконки](#иконки)); можно вместе с `Text` или без него. |
| `Position` | UDim2 / Vector2 / table / number | `24, 96` | Позиция кнопки на экране. |
| `AnchorPoint` | Vector2 / table | `(0, 0)` | Точка привязки; при перетаскивании нормализуется в `(0, 0)`. |
| `Size` | UDim2 / number / `"auto"` | авто по контенту | Размер; число задаёт квадрат; контент масштабируется под фиксированный размер. |
| `Width`, `Height` | number | — | Фиксированная ширина/высота по отдельности (вторая ось остаётся авто). |
| `Style` | string | `"default"` | `"default"` — тёмная карточка, `"primary"`/`"accent"` — зелёная, `"danger"`/`"error"` — красная. |
| `BackgroundColor` / `Color` | Color3 | — | Свой фон (перекрывает `Style`). |
| `HoverColor`, `PressColor` | Color3 | — | Свои цвета наведения/нажатия. |
| `TextColor`, `IconColor` | Color3 | `Theme.Text` / белый | Цвет текста и иконки. |
| `BorderColor` / `StrokeColor` | Color3 | `Theme.Border` | Цвет обводки (1 px). |
| `CornerRadius` / `Radius` | number | `6` | Скругление углов. |
| `BackgroundTransparency` / `Transparency` | number | `0` | Прозрачность фона (0–1). |
| `PaddingX`, `PaddingY`, `Padding` | number | `12` | Внутренние отступы; `Padding` задаёт оба. |
| `Gap` / `Spacing` | number | `8` | Расстояние между иконкой и текстом. |
| `TextScale` / `FontScale`, `IconScale` | number | авто | Явный масштаб текста/иконки (иначе подбирается под `Size`). |
| `EdgeMargin` / `Margin` | number | `min(12, 3% экрана)` | Минимальный отступ от краёв экрана при ограничении позиции. |
| `Draggable` / `Movable` | boolean | `true` | Разрешить перетаскивание мышью и тачем. |
| `Enabled` / `Disabled` | boolean | `true` / `false` | Включена ли кнопка (выключенная не вызывает колбэки). |
| `Visible` | boolean | `true` | Начальная видимость. |
| `Id` / `InstanceName` | string | `FloatingButton_<n>` | Имя `Frame`. |
| `Tooltip` / `Tip` | string | — | Всплывающая подсказка. |
| `Callback` / `OnClick` / `OnPressed` | function | — | Клик (вызывается с объектом кнопки). |
| `OnRightClick` / `OnSecondaryClick` / `RightClick` | function | — | Правый клик мыши. |
| `OnDragStart`, `OnMoved` (или `OnMove`), `OnDragEnd` | function | — | Колбэки перетаскивания: `(button, position)`. |

| Метод | Описание |
|---|---|
| `button:SetText(text)` / `GetText()` | Изменить/получить надпись (`nil`/`false` убирает текст). |
| `button:SetIcon(name)` / `GetIcon()` | Изменить/получить иконку (`nil` убирает иконку). |
| `button:SetPosition(pos)` / `GetPosition()` | Переместить (с ограничением по экрану) / получить `UDim2` позиции. `SetPosition(x, y)` тоже работает. |
| `button:GetAbsolutePosition()` | Левый верхний угол кнопки в пикселях экрана (`Vector2`). |
| `button:SetSize(size)` / `GetSize()` | Задать размер (`UDim2`, `(w, h)` или `nil` — авто) / получить `UDim2`. |
| `button:SetEnabled(bool)` / `GetEnabled()` | Вкл/выкл (визуально и функционально). |
| `button:SetVisible(bool)` / `GetVisible()` | Показать/скрыть (скрытая кнопка не перетаскивается и не показывает тултип). |
| `button:SetDraggable(bool)` / `GetDraggable()` | Разрешить/запретить перетаскивание (`SetMovable`/`GetMovable` — синонимы). |
| `button:SetCallback(fn)` / `SetRightClickCallback(fn)` | Заменить колбэки клика/правого клика во время работы. |
| `button:IsDragging()` | `true`, если кнопку сейчас перетаскивают. |
| `button:Flash()` | Проиграть вспышку клика программно. |
| `button:Destroy()` | Отключить соединения и удалить кнопку. |

Поведение:

- Перетаскивание начинается после смещения указателя на 4 px (чтобы обычный клик не сдвигал кнопку); после перетаскивания клик-колбэк не срабатывает.
- Кнопка всегда ограничивается пределами экрана (с отступом) при перетаскивании, `SetPosition` и изменении `ViewportSize`. Если кнопка выходила за край, её `AnchorPoint` сбрасывается на `(0, 0)`.
- Иконка и текст автоматически масштабируются, чтобы поместиться в фиксированный `Size`/`Width`/`Height`; без фиксированного размера кнопка растягивается по контенту.
- `AddFloatingButton(options)` — псевдоним `CreateFloatingButton(options)`; можно передать просто строку: `Window:CreateFloatingButton("MENU")`.

### Уведомления

```lua
local handle = Window:Notify({
    Title = "Saved",
    Content = "Your settings were written to config.json",
    Type = "success",   -- "info" (по умолч.), "success", "warning", "error"
    Icon = "book_normal", -- необязательно; переопределяет иконку типа
    Duration = 4,       -- секунды; <= 0 — не закрывается само
})
-- handle.Dismiss() — закрыть программно
-- handle.Frame — Frame карточки
```

Особенности:

- Тип задаёт цвет акцента, иконку по умолчанию и заголовок по умолчанию: `info` → синий/`book_normal`/«Info», `success` → зелёный/`emerald`/«Success», `warning` → янтарный/пиксельная иконка `warning`/«Warning», `error` → красный/`fireball`/«Error».
- Карточка выезжает справа, полоса внизу плавно уменьшается в течение `Duration`. При закрытии карточка уезжает вправо и слот складывается, остальные уведомления сдвигаются.
- Допускается не более 4 уведомлений одновременно: при показе пятого самое старое закрывается.
- Текст `Content` переносится (sans 13), помещается до двух строк; заголовок рисуется пиксельным шрифтом (не-ASCII автоматически уходит в sans-фолбэк).

---

## Тема

Цвета по умолчанию (палитра подобрана по `gui_preview.webp`):

| Ключ | RGB | Где используется |
|---|---|---|
| `Bg` | `26,26,26` | Фон окна и контента |
| `TitleBar` | `18,18,18` | Заголовок окна |
| `Sidebar` | `31,31,31` | Боковое меню |
| `TabActive` | `46,46,46` | Активная вкладка |
| `TabHover` | `38,38,38` | Подсветка вкладки |
| `Row` | `40,40,40` | Строки/карточки элементов |
| `RowHover` | `52,52,52` | Наведение на строку |
| `RowPress` | `33,33,33` | Нажатие на строку |
| `Field` | `22,22,22` | Поля ввода, панели, тултип |
| `Notif` | `31,31,31` | Карточка уведомления |
| `OptionHover` | `57,57,57` | Наведение на пункт списка |
| `Text` | `242,242,242` | Основной текст |
| `TextMuted` | `163,163,163` | Вторичный текст |
| `TextDim` | `115,115,115` | Приглушённый текст/placeholder |
| `Stroke` | `72,72,72` | Обводки полей и переключателей |
| `Border` | `10,10,10` | Внешние рамки/разделители |
| `Accent` | `60,133,39` | Зелёный акцент (кнопка PLAY, активная полоса, прогресс) |
| `AccentHover` | `74,154,50` | Акцент при наведении |
| `AccentPress` | `48,110,32` | Акцент при нажатии |
| `AccentLight` | `146,214,110` | Значения слайдеров, выбранные пункты, иконки |
| `SwitchOff` | `48,48,48` | Выключенный тумблер |
| `Info` | `88,145,214` | Синий акцент |
| `Warning` | `224,168,46` | Янтарный акцент |
| `Danger` | `196,54,54` | Красный акцент (закрытие) |

Пример переопределения:

```lua
local Window = Library:CreateWindow({
    Title = "NETHER HUB",
    Theme = {
        Accent = Color3.fromRGB(196, 54, 54),
        AccentHover = Color3.fromRGB(224, 80, 80),
        AccentPress = Color3.fromRGB(150, 36, 36),
    },
})
```

Переопределение меняет глобальную таблицу `Library.Theme`, поэтому применяется ко всем создаваемым после этого окнам.

---

## Иконки

Доступные имена (параметр `Icon` у окна/вкладок/кнопок/лейблов/уведомлений, а также иконка по умолчанию для уведомлений):

**Изометрические блоки 32×32** (для вкладок, заголовка окна; `scale 1` = 32 px):
`iso_grass_block`, `iso_diamond_block`, `iso_bookshelf`, `iso_crafting_table`, `iso_tnt`, `iso_furnace`.

**Предметы 16×16** (для кнопок, лейблов, уведомлений; `scale 1` = 16 px):
`apple_golden`, `arrow`, `blaze_powder`, `bone`, `book_normal`, `bow_standby`, `clock`, `compass`, `diamond`, `diamond_pickaxe`, `diamond_sword`, `emerald`, `ender_eye`, `ender_pearl`, `fireball`, `fireworks`, `flint_and_steel`, `gold_ingot`, `iron_sword`, `map_filled`, `nether_star`, `paper`, `potion_bottle_drinkable`, `shears`, `skull_steve`, `spider_eye`.

**Белые пиксельные глифы** (используются внутри библиотеки, можно применять и в своих элементах — они тонируются цветом):
`close`, `minimize`, `restore`, `chevron_down`, `chevron_right`, `check`, `search`, `sliders`, `warning`, `info`, `plus`, `minus`, `dot`.

Рекомендации:

- Для вкладок и заголовка окна используйте `iso_*` (32×32).
- Для кнопок (`CreateButton`), лейблов (`CreateLabel`) и уведомлений используйте предметы 16×16 — кнопка рассчитана на иконку шириной 16 px (текст начинается с x=34).
- Если иконка не найдена, библиотека подставит `iso_grass_block` (или первую доступную), поэтому опечатка не приведёт к ошибке.

---

## Управление

| Действие | Как |
|---|---|
| Переключить вкладку | Клик по вкладке в сайдбаре |
| Перетащить окно | Зажать ЛКМ/палец на заголовке окна и двигать в любом направлении в пределах экрана; свёрнутое окно — только влево/вправо |
| Свернуть/развернуть | Кнопка «—» в заголовке (иконка меняется на «restore») или `Window:Minimize()` |
| Закрыть | Кнопка «×» в заголовке или `Window:Destroy()` |
| Показать/скрыть окно | `RightShift` (по умолчанию; не срабатывает, если фокус в TextBox) |
| Слайдер | Зажать и вести по строке/полосе (мышь или тач) |
| Color picker | Клик по строке — раскрыть; тянуть курсор в SV-квадрате или по полосе тона; вводить HEX/RGB |
| Dropdown | Клик по строке — раскрыть/закрыть; клик по пункту — выбрать |
| Keybind | Клик по строке → нажать клавишу; `Backspace`/`Delete` — очистить; `Escape` — отмена |
| Tooltip | Навести курсор на элемент с `Tooltip` |
| Плавающая кнопка | Клик — `Callback`; правый клик — `OnRightClick`; зажать и потянуть (если `Draggable`) — переместить в пределах экрана |

Адаптивность: размер экрана определяется через `workspace.CurrentCamera.ViewportSize` (с запасным вариантом по размеру `ScreenGui`). Масштаб окна через `UIScale`:

```lua
m = min(12, viewport.X * 0.03, viewport.Y * 0.03)  -- отступ от краёв
scale = min(1, (viewport.X - 2*m) / Width, (viewport.Y - 2*m) / Height)
```

Нижнего ограничения масштаба нет — окно всегда помещается на экране целиком, даже на очень маленьком. Масштаб и позиция пересчитываются при изменении `ViewportSize` (поворот экрана, изменение размера окна). Уведомления и tooltips также ограничиваются размерами экрана.

---

## Шрифты и чёткость

- **Пиксельный шрифт** — Minecrafter (из `minecraft-textures/font-for-title.zip`). Roblox не умеет загружать локальные TTF-файлы, поэтому из шрифта заранее отрендерен атлас глифов `font.png` (ASCII 32–126). В рантайме `PixelText` собирает надписи из `ImageLabel` с `ImageRectOffset`/`ImageRectSize`, целочисленными координатами и `ResampleMode = Enum.ResamplerMode.Pixelated` — поэтому пиксели остаются чёткими, без мыла.
- **Sans-serif** — `BuilderSans` / `BuilderSansMedium` / `BuilderSansBold` (новые шрифты Roblox), с откатом на `Gotham`/`GothamBold` через `pcall`, если их нет в клиенте.
- **Иконки** — атлас `icons.png`: предметы из `minecraft-textures/icons-and-textures-pack/mc-icons-master/src/items`, изометрические блоки 32×32 сгенерированы из текстур `src/blocks`, служебные глифы нарисованы попиксельно. Всё рисуется в нативных размерах или в целых множителях (×2) с `Pixelated`-ресемплингом.
- **Кириллица**: пиксельный атлас содержит только ASCII. Если в `Title`, `Name` кнопки, заголовок секции или уведомления попадает не-ASCII символ (кириллица и т.п.), соответствующий `PixelText` **автоматически** переключается на sans-serif-фолбэк. Ошибок нет, но стиль надписи будет обычным. Для аутентичного вида используйте английские надписи в пиксельных заголовках, а русский — в `Desc`, `Content` параграфов/уведомлений и в `README`.

---

## Как это устроено

1. При загрузке `MinecraftUI.lua` декодирует встроенные base64-атласы.
2. При первом `CreateWindow`:
   - создаёт папку `MinecraftUI` (если есть `makefolder`/`isfolder`);
   - пишет `MinecraftUI/font.png` и `MinecraftUI/icons.png` через `writefile`;
   - получает их через `getcustomasset("MinecraftUI/font.png")` и `getcustomasset("MinecraftUI/icons.png")`.
3. Создаётся `ScreenGui` (`IgnoreGuiInset = true`, `ResetOnSpawn = false`, `ZIndexBehavior = Sibling`, `DisplayOrder = 9999`) в `gethui()` (или `CoreGui`, или `PlayerGui`).
4. Внутри — `Frame` `Window` 760×480 с `UIScale`, заголовком, сайдбаром, контентом и шапкой; страницы вкладок — `ScrollingFrame` с ручным `CanvasSize` (пересчитывается по `UIListLayout.AbsoluteContentSize / UIScale`), `ElasticBehavior = Never` и `UIListLayout`.
5. Уведомления, тултип и плавающие кнопки — отдельные слои внутри `ScreenGui` (ZIndex 20, 100 и 60 соответственно), поэтому не обрезаются границами окна.
6. Все анимации — только `TweenService`; никаких `Rotation` у текста (вращается только иконка-стрелка дропдауна/color picker'а).

---

## Решение проблем

| Проблема | Причина / решение |
|---|---|
| Иконки не видны, шрифт обычный | Экзекутор не поддерживает `writefile`/`getcustomasset` или запись в рабочую папку запрещена. Библиотека автоматически включила фолбэк. Нужен экзекутор с UNC-функциями (`writefile`, `readfile`, `isfolder`, `makefolder`, `getcustomasset`). |
| Иконки и шрифт появились не сразу | Убедись, что `MinecraftUI/font.png` и `MinecraftUI/icons.png` реально созданы в workspace экзекутора; перезапусти скрипт. Удаление папки `MinecraftUI` заставит пересоздать файлы. |
| `Could not load MinecraftUI.lua` в Example | Экзекутор блокирует `game:HttpGet` или нет доступа к GitHub. Скачай `MinecraftUI.lua` и положи рядом с `Example.lua` (запасной локальный вариант). |
| Текст в заголовках мыльный | Старая версия Roblox/экзекутора игнорирует `ResampleMode = Pixelated`. Обнови клиент/экзекутор; на актуальных версиях текст чёткий. |
| Окно слишком маленькое/большое | Масштаб автоматический: окно всегда вписывается в экран. Можно передать свои `Width`/`Height` в `CreateWindow` (дизайн рассчитан на 760×480). |
| `RightShift` не скрывает окно | Фокус находится в `TextBox` (защита от перехвата ввода) или в `ToggleKey` передано `false` / другая клавиша. |
| Скрипт выдаёт `[MinecraftUI] callback error` | Ошибка в твоём `Callback`. Интерфейс продолжает работать; смотри текст ошибки в консоли (F9). |
| Дропдаун/color picker уходит за нижний край | Он раскрывается внутри прокручиваемой страницы вкладки — прокрути страницу вниз. |
| Слишком много уведомлений | Одновременно показываются максимум 4; при создании нового самое старое закрывается. |

---

## Ограничения

- Библиотека рассчитана на **клиентскую** сторону (LocalScript / выполнение в экзекуторе); серверные скрипты Roblox Studio не поддерживают `writefile`/`getcustomasset`/`gethui`.
- Активное окно — одно на родителя (`gethui()`/`CoreGui`): повторный `CreateWindow` заменяет предыдущее окно.
- `Section` не создаёт отдельного контейнера: `Section:Destroy()` удаляет только элементы, созданные через этот объект секции.
- Заголовки уведомлений и элементов, нарисованные пиксельным шрифтом, поддерживают только ASCII; остальное автоматически отображается sans-serif.
- Tooltip однострочный; очень длинный текст обрезается многоточием.
- Правый клик по плавающей кнопке (`OnRightClick`) работает только с мышью; на тач-устройствах используйте основной `Callback`.
- `CreateWindow` с нестандартными `Width`/`Height` не пересобирает внутреннюю сетку (сайдбар 176 px, отступы 28/24 px), поэтому сильно уменьшать окно не рекомендуется.
- Пресеты color picker'а и палитра темы — фиксированные (редактируются в исходнике при необходимости).
