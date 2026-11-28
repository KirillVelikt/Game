# Травматолог: Рентген — Unity

Начальный Unity-проект для переноса 3D-симулятора. Сцена и базовая комната создаются кодом при запуске; исходный Kotlin/Godot-код в репозитории сохранён отдельно.

## Открытие
Открой папку `unity/` в Unity Hub с Unity 2022.3 LTS. Для Android установи Android Build Support, SDK/NDK Tools и OpenJDK через Unity Hub.

## Сборка
Для локальной сборки выбери Android в Build Settings и включи сцену bootstrap (добавить сцену с `GameBootstrap` на пустом объекте). Для CI потребуется настроить Unity license activation в GitHub Actions; без этого облачная сборка может не стартовать. Это пока каркас переноса, не готовая полноценная игра.
