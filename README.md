# Win10Start — родное меню «Пуск» Windows 10 для панели WinRust

Маленькая программа для тех, кто поставил [WinRust](https://github.com/HuhDept/WinRust) (панель задач `topbar`), но хочет, чтобы кнопка «Пуск» и клавиша Win открывали **родное меню «Пуск» Windows 10**, а не меню WinRust.

![Родное меню «Пуск» Windows 10, открытое с панели WinRust](assets/start.png)

## Зачем это нужно

В WinRust есть настройка «Пуск или клавиша Win открывают другую программу» (`topbar-start-program.txt`). Но отдельной программы «открыть родной Пуск» в Windows нет: меню «Пуск» — часть оболочки. Если указать в настройке обычный проводник или `explorer.exe`, меню не откроется.

`Win10Start.exe` делает одну вещь: посылает системе **Ctrl+Esc**. Это стандартное сочетание, которое открывает родное меню «Пуск». WinRust запускает этот файл по нажатию кнопки «Пуск» и клавиши Win — и открывается знакомое меню Windows 10 с плитками.

## Что нужно

- Windows 10 (на Windows 11 тоже откроется родное меню, но оно выглядит иначе).
- Установленный WinRust с панелью **topbar**.
- **Родной проводник Windows должен быть оболочкой.** В установщике WinRust не должен стоять компонент «Замена Проводника» (`rust-explorer`). Если он установлен, уберите его: нажмите на его кубик в установщике WinRust. Панель `topbar` и остальные программы WinRust остаются.

  Почему так: родное меню «Пуск» открывается только тогда, когда оболочкой служит `explorer.exe`. Когда WinRust заменяет проводник своим `rust-explorer`, Windows не даёт открыть родное меню никакой программе.

## Установка

1. Скачай `Win10Start.exe` и `install.ps1` из этого репозитория (или весь архив релиза).
2. Положи их в одну папку и запусти в PowerShell:

   ```powershell
   powershell -ExecutionPolicy Bypass -File install.ps1
   ```

   Скрипт:
   - копирует `Win10Start.exe` в `%LOCALAPPDATA%\Programs\Win10Start`;
   - пишет путь к нему в `%APPDATA%\topbar-start-program.txt`;
   - перезапускает панель WinRust, чтобы настройка применилась.

3. Готово: кнопка «Пуск» на панели и клавиша Win открывают родное меню Windows 10.

### Вручную, без скрипта

1. Скопируй `Win10Start.exe` в папку, например `C:\Tools\Win10Start\`.
2. Создай файл `%APPDATA%\topbar-start-program.txt` с одной строкой:

   ```
   "C:\Tools\Win10Start\Win10Start.exe"
   ```

3. Перезапусти панель WinRust (`topbar.exe`) или перезагрузи компьютер.

## Удаление

```powershell
powershell -ExecutionPolicy Bypass -File install.ps1 -Uninstall
```

Скрипт удаляет файл, настройку и перезапускает панель. Кнопка «Пуск» снова открывает меню WinRust. Вручную: удали `%APPDATA%\topbar-start-program.txt` и папку `%LOCALAPPDATA%\Programs\Win10Start`, затем перезапусти `topbar.exe`.

## Как это работает

```csharp
[DllImport("user32.dll")]
static extern void keybd_event(byte vk, byte scan, uint flags, UIntPtr extra);

keybd_event(0x11, 0, 0, UIntPtr.Zero); // Ctrl вниз
keybd_event(0x1B, 0, 0, UIntPtr.Zero); // Esc вниз
keybd_event(0x1B, 0, 2, UIntPtr.Zero); // Esc вверх
keybd_event(0x11, 0, 2, UIntPtr.Zero); // Ctrl вверх
```

Больше ничего: ни окон, ни сети, ни автозапуска. Файл весит 4 КБ.

## Сборка

Нужен только Windows (C#-компилятор входит в .NET Framework 4.x):

```bat
build.bat
```

Или вручную:

```bat
%WINDIR%\Microsoft.NET\Framework64\v4.0.30319\csc.exe /target:winexe /out:Win10Start.exe Win10Start.cs
```

## А есть ли готовые альтернативы

- **Open-Shell** — своя классическая кнопка «Пуск» (в стиле Windows 7), а не родное меню Windows 10.
- **AutoHotkey** — скрипт `Send "^Esc"` делает то же самое, но требует ставить AutoHotkey.
- Встроенной настройки в WinRust «открывать родное меню Windows» нет.

Готовой маленькой программы именно для этой связки (WinRust `topbar` + родное меню Windows 10) на GitHub не нашлось, поэтому она здесь.

## English

A tiny helper for [WinRust](https://github.com/HuhDept/WinRust). It makes the WinRust bar's Start button and the Win key open the native Windows 10 Start menu instead of the WinRust menu.

Requirements: Windows 10, WinRust with `topbar`, and Windows Explorer as the shell (remove WinRust's "Explorer replacement" / `rust-explorer` component; keep the bar).

Install: put `Win10Start.exe` and `install.ps1` in one folder, then run `powershell -ExecutionPolicy Bypass -File install.ps1`. It copies the exe to `%LOCALAPPDATA%\Programs\Win10Start`, sets `%APPDATA%\topbar-start-program.txt` and restarts the bar. Uninstall with `-Uninstall`.

How it works: the exe sends Ctrl+Esc, the standard shortcut for the native Start menu. Build with `build.bat` (uses the C# compiler from .NET Framework 4.x).

## Лицензия

MIT, см. [LICENSE](LICENSE).
