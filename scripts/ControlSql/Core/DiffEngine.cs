using System;
using System.Collections.Generic;
using System.Linq;
using ControlSql.Models;

namespace ControlSql.Core;

/// <summary>
/// Сравнение текстов, построение DIFF
/// </summary>
public class DiffEngine
{
    /// <summary>
    /// Сравнить два текста
    /// </summary>
    public DiffResult Compare(string leftText, string rightText)
    {
        var leftLines = (leftText ?? "").Split('\n').Select(l => l.TrimEnd('\r')).ToArray();
        var rightLines = (rightText ?? "").Split('\n').Select(l => l.TrimEnd('\r')).ToArray();

        var result = new DiffResult();
        var diffLines = new List<DiffLine>();

        // LCS (Longest Common Subsequence) для построения diff
        var lcs = ComputeLcs(leftLines, rightLines);
        
        int leftIdx = 0, rightIdx = 0, lcsIdx = 0;
        int leftLineNum = 1, rightLineNum = 1;

        while (leftIdx < leftLines.Length || rightIdx < rightLines.Length)
        {
            if (lcsIdx < lcs.Count && leftIdx < leftLines.Length && rightIdx < rightLines.Length
                && leftLines[leftIdx] == lcs[lcsIdx] && rightLines[rightIdx] == lcs[lcsIdx])
            {
                // Строка без изменений
                diffLines.Add(new DiffLine
                {
                    Type = DiffLineType.Unchanged,
                    LeftLineNum = leftLineNum++,
                    RightLineNum = rightLineNum++,
                    Content = leftLines[leftIdx]
                });
                result.LinesUnchanged++;
                leftIdx++;
                rightIdx++;
                lcsIdx++;
            }
            else if (rightIdx < rightLines.Length && (lcsIdx >= lcs.Count || rightLines[rightIdx] != lcs[lcsIdx]))
            {
                // Строка добавлена (справа)
                diffLines.Add(new DiffLine
                {
                    Type = DiffLineType.Added,
                    RightLineNum = rightLineNum++,
                    Content = rightLines[rightIdx]
                });
                result.LinesAdded++;
                rightIdx++;
            }
            else if (leftIdx < leftLines.Length && (lcsIdx >= lcs.Count || leftLines[leftIdx] != lcs[lcsIdx]))
            {
                // Строка удалена (слева)
                diffLines.Add(new DiffLine
                {
                    Type = DiffLineType.Removed,
                    LeftLineNum = leftLineNum++,
                    Content = leftLines[leftIdx]
                });
                result.LinesRemoved++;
                leftIdx++;
            }
        }

        result.DiffLines = diffLines;
        result.AreEqual = result.LinesAdded == 0 && result.LinesRemoved == 0;
        result.DiffText = FormatDiffText(diffLines);

        return result;
    }

    /// <summary>
    /// Сравнить текст со слепком
    /// </summary>
    public CheckResult CompareWithSnapshot(string objectName, SqlObjectType objectType, 
        string? snapshotText, string? dbText)
    {
        var result = new CheckResult
        {
            ObjectName = objectName,
            ObjectType = objectType
        };

        if (snapshotText == null)
        {
            result.Result = CheckResultType.NoSnapshot;
            return result;
        }

        if (dbText == null)
        {
            result.Result = CheckResultType.ObjectNotFound;
            return result;
        }

        result.SnapshotHash = SnapshotManager.ComputeHash(snapshotText);
        result.DbHash = SnapshotManager.ComputeHash(dbText);

        if (result.SnapshotHash == result.DbHash)
        {
            result.Result = CheckResultType.Match;
        }
        else
        {
            result.Result = CheckResultType.Conflict;
            var diff = Compare(snapshotText, dbText);
            result.DiffText = diff.DiffText;
        }

        return result;
    }

    private static List<string> ComputeLcs(string[] left, string[] right)
    {
        int m = left.Length, n = right.Length;
        var dp = new int[m + 1, n + 1];

        for (int i = 1; i <= m; i++)
        {
            for (int j = 1; j <= n; j++)
            {
                if (left[i - 1] == right[j - 1])
                    dp[i, j] = dp[i - 1, j - 1] + 1;
                else
                    dp[i, j] = Math.Max(dp[i - 1, j], dp[i, j - 1]);
            }
        }

        // Восстановление LCS
        var lcs = new List<string>();
        int x = m, y = n;
        while (x > 0 && y > 0)
        {
            if (left[x - 1] == right[y - 1])
            {
                lcs.Insert(0, left[x - 1]);
                x--;
                y--;
            }
            else if (dp[x - 1, y] > dp[x, y - 1])
                x--;
            else
                y--;
        }

        return lcs;
    }

    private static string FormatDiffText(List<DiffLine> lines)
    {
        var sb = new System.Text.StringBuilder();
        sb.AppendLine("--- Слепок (исходная версия)");
        sb.AppendLine("+++ БД (текущая версия)");

        foreach (var line in lines)
        {
            var prefix = line.Type switch
            {
                DiffLineType.Unchanged => " ",
                DiffLineType.Added => "+",
                DiffLineType.Removed => "-",
                _ => " "
            };

            var leftNum = line.LeftLineNum?.ToString() ?? "";
            var rightNum = line.RightLineNum?.ToString() ?? "";
            
            sb.AppendLine($"{prefix} {leftNum,4} {rightNum,4}  {line.Content}");
        }

        return sb.ToString();
    }
}
