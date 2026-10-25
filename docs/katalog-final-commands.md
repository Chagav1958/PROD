РР — продолжаем. Stage 1 (кодировка + sanitization) уже в коде, Stage 2 (Markdown-кэш) изменения применены в DescriptionCache.cs. Build проходит с 0 ошибками.

Осталось выполнить 2 команды для завершения:
1. `Remove-Item "C:\AIS\AI\Prod\services\Katalog\data\descriptions" -Recurse -Force`
2. `& "C:\AIS\AI\Prod\services\Katalog\Katalog.Cli\bin\Release\net6.0\katalog.exe" update --full`

После этого проект будет на стадии "полностью реализован Stage 1 и Stage 2" согласно специке v1.2.

Есть ли команда №1 и №2 для выполнения?