using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.IO;
using System.Linq;
using System.Runtime.InteropServices;
using System.Text;
using System.Text.Json;
using System.Text.RegularExpressions;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;
using System.Windows.Interop;
using System.Windows.Media;
using Microsoft.Web.WebView2.Wpf;

namespace Show_GovtPult
{
    /// <summary>ДО «Документы» по СТАНДАРТ-ДОКУМЕНТ-1 (версия 1.1) и СТАНДАРТ2:
    /// слева — перечень ДОКУМЕНТОВ (только наименование из содержимого файла) с поиском,
    /// справа — только те табы (pdf/html/md), для которых у документа есть файл,
    /// над просмотрщиком — путь, размер, дата создания и дата изменения,
    /// между панелями — сплиттер, поиск по тексту документа со строгим режимом.</summary>
    public partial class DocViewerWindow : Window
    {
        private readonly string _root;
        private List<DocItem> _allDocs = new();
        private List<DocItem> _docs = new();
        private bool _closed;
        private string? _curPdf, _curHtml, _curMd;
        private string? _shownKey;
        private bool _shownPdf, _shownHtml, _shownMd;
        private readonly HashSet<WebView2> _navHooked = new();

        private static readonly string[] Allowed = { ".md", ".html", ".pdf" };

        private readonly string? _preselect;

        public DocViewerWindow(string root, string title) : this(root, title, null) { }

        /// <summary>Открыть окно «Документы» с предвыбранным документом (замечание id=15):
        /// preselectPath — полный путь к файлу .md/.html/.pdf; окно выберет документ,
        /// содержащий этот файл, и покажет его в первом доступном табе.</summary>
        public DocViewerWindow(string root, string title, string? preselectPath)
        {
            InitializeComponent();
            _root = root;
            Title = title;
            TxtTitle.Text = title;
            TxtTitleShadow.Text = title;
            _preselect = preselectPath;
            Journal.Log("INFO", $"docviewer_constructed root={root} title={title} preselect={preselectPath}");
        }

        protected override void OnClosed(EventArgs e)
        {
            // WebView2 нельзя оставлять на завершение диспетчера — иначе
            // «CoreWebView2 members cannot be accessed after the control is disposed».
            _closed = true;
            try { WvPdf?.Dispose(); } catch { }
            try { WvHtml?.Dispose(); } catch { }
            try { WvMd?.Dispose(); } catch { }
            base.OnClosed(e);
        }

        // ---------- Загрузка ----------

        private async void Window_Loaded(object sender, RoutedEventArgs e)
        {
            Journal.Log("INFO", "docviewer_loaded");
            ApplyRoundedRegion();
            LoadDocuments();
            // Сразу показываем выбранный документ в первом доступном табе (замечание 3).
            await EnsureAndLoadSelectedAsync();
            TxtStatus.Text = _allDocs.Count > 0
                ? $"Документов: {_allDocs.Count}. Просмотрщик готов."
                : "Документы не найдены.";
        }

        /// <summary>Просмотрщик таба инициализируется при первом показе таба:
        /// WebView2 внутри НЕвыбранного TabItem не создаётся (WPF не материализует содержимое),
        /// поэтому EnsureCoreWebView2Async там не завершается.</summary>
        private async System.Threading.Tasks.Task EnsureViewerAsync(WebView2 wv)
        {
            if (_closed || wv.CoreWebView2 != null) return;
            try
            {
                await wv.EnsureCoreWebView2Async();
                var core = wv.CoreWebView2;
                if (core != null && _navHooked.Add(wv))
                {
                    core.NavigationCompleted += (_, ev) =>
                        Journal.Log(ev.IsSuccess ? "INFO" : "ERROR",
                            $"docviewer_nav ok={ev.IsSuccess} status={ev.WebErrorStatus} uri={wv.Source}");
                }
                Journal.Log("INFO", "docviewer_viewer_ready");
            }
            catch (Exception ex)
            {
                if (!_closed)
                {
                    TxtStatus.Text = "WebView2 не инициализирован: " + ex.Message;
                    Journal.Log("ERROR", "docviewer_webview_init: " + ex.Message);
                }
            }
        }

        /// <summary>Инициализирует просмотрщик текущего таба и загружает в него документ.</summary>
        private async System.Threading.Tasks.Task EnsureAndLoadSelectedAsync()
        {
            if (_closed) return;
            var tab = Tabs.SelectedItem as TabItem;
            if (tab == null || tab.Visibility != Visibility.Visible) return;
            var wv = ViewerOf(tab);
            if (wv == null) return;
            string? path = PathOf(tab);
            if (!FileOk(path)) return;
            if (wv.CoreWebView2 == null)
            {
                TxtStatus.Text = "Инициализация просмотрщика…";
                await EnsureViewerAsync(wv);
                if (_closed) return;
            }
            LoadInto(wv, path, ReferenceEquals(tab, TiMd));
            TxtStatus.Text = $"Показан формат «{tab.Header}»: {Path.GetFileName(path)}";
        }

        private WebView2? ViewerOf(TabItem tab) =>
            ReferenceEquals(tab, TiPdf) ? WvPdf :
            ReferenceEquals(tab, TiHtml) ? WvHtml :
            ReferenceEquals(tab, TiMd) ? WvMd : null;

        private string? PathOf(TabItem tab) =>
            ReferenceEquals(tab, TiPdf) ? _curPdf :
            ReferenceEquals(tab, TiHtml) ? _curHtml :
            ReferenceEquals(tab, TiMd) ? _curMd : null;

        private void Tabs_SelectionChanged(object sender, SelectionChangedEventArgs e)
        {
            if (_closed) return;
            TxtSearchInfo.Text = "";
            _ = EnsureAndLoadSelectedAsync();
        }

        private void LoadDocuments()
        {
            var groups = new Dictionary<string, DocItem>(StringComparer.OrdinalIgnoreCase);
            var list = new List<DocItem>();
            try
            {
                if (Directory.Exists(_root))
                {
                    foreach (var f in Directory.EnumerateFiles(_root, "*.*", SearchOption.AllDirectories))
                    {
                        string ext = Path.GetExtension(f).ToLowerInvariant();
                        if (!Allowed.Contains(ext)) continue;
                        string baseName = Path.GetFileNameWithoutExtension(f);
                        string dir = Path.GetDirectoryName(f) ?? "";
                        string key = dir + "|" + baseName;
                        if (!groups.TryGetValue(key, out var g))
                        {
                            g = new DocItem
                            {
                                Key = key,
                                BaseName = baseName,
                                RelDir = Path.GetDirectoryName(Path.GetRelativePath(_root, f)) ?? "",
                                Modified = new FileInfo(f).LastWriteTime.ToString("yyyy-MM-dd HH:mm")
                            };
                            groups[key] = g;
                            list.Add(g);
                        }
                        if (ext == ".md") g.Md = f;
                        else if (ext == ".html") g.Html = f;
                        else if (ext == ".pdf") g.Pdf = f;
                    }
                }
            }
            catch (Exception ex)
            {
                TxtStatus.Text = "Ошибка сканирования: " + ex.Message;
                Journal.Log("ERROR", "docviewer_scan: " + ex.Message);
            }

            foreach (var g in list) g.Title = ExtractTitle(g);
            _allDocs = list.OrderBy(d => d.RelDir)
                           .ThenBy(d => d.Title, StringComparer.CurrentCultureIgnoreCase).ToList();
            Journal.Log("INFO", $"docviewer_docs loaded={_allDocs.Count} root={_root}");
            ApplyDocFilter(selectFirst: true);
            if (!string.IsNullOrEmpty(_preselect)) SelectByPath(_preselect!);
        }

        /// <summary>Выбрать документ, содержащий указанный файл (предвыбор, замечание id=15).</summary>
        private void SelectByPath(string path)
        {
            try
            {
                var d = _allDocs.FirstOrDefault(x =>
                    PathEq(x.Md, path) || PathEq(x.Html, path) || PathEq(x.Pdf, path));
                if (d == null) return;
                if (!_docs.Contains(d)) { TxtSearchDocs.Text = ""; ApplyDocFilter(selectFirst: true); }
                if (!_docs.Contains(d)) return;
                GridDocs.SelectedItem = d;
                GridDocs.ScrollIntoView(d);
                ShowDocument(d);
                Journal.Log("INFO", $"docviewer_preselect path={path}");
            }
            catch (Exception ex) { Journal.Log("ERROR", "docviewer_preselect: " + ex.Message); }
        }

        private static bool PathEq(string? a, string b)
        {
            if (string.IsNullOrEmpty(a)) return false;
            try { return string.Equals(Path.GetFullPath(a), Path.GetFullPath(b), StringComparison.OrdinalIgnoreCase); }
            catch { return false; }
        }

        /// <summary>Наименование документа — из текста внутри файла (md — первый заголовок; html — title/h1).</summary>
        private static string ExtractTitle(DocItem g)
        {
            try
            {
                if (!string.IsNullOrEmpty(g.Md) && File.Exists(g.Md))
                {
                    foreach (var line in File.ReadLines(g.Md).Take(200))
                    {
                        string t = line.Trim();
                        if (t.StartsWith("# "))
                        {
                            string h = t.Substring(2).Trim();
                            if (h.Length > 0) return h;
                        }
                    }
                    foreach (var line in File.ReadLines(g.Md).Take(50))
                    {
                        string t = line.Trim();
                        if (t.Length > 0 && !t.StartsWith("```")) return t;
                    }
                }
                if (!string.IsNullOrEmpty(g.Html) && File.Exists(g.Html))
                {
                    string html = File.ReadAllText(g.Html);
                    var m = Regex.Match(html, @"<title[^>]*>(.*?)</title>", RegexOptions.IgnoreCase | RegexOptions.Singleline);
                    if (m.Success && m.Groups[1].Value.Trim().Length > 0) return CleanHtml(m.Groups[1].Value);
                    m = Regex.Match(html, @"<h1[^>]*>(.*?)</h1>", RegexOptions.IgnoreCase | RegexOptions.Singleline);
                    if (m.Success && m.Groups[1].Value.Trim().Length > 0) return CleanHtml(m.Groups[1].Value);
                }
            }
            catch { }
            return g.BaseName;
        }

        private static string CleanHtml(string s)
        {
            s = Regex.Replace(s, "<[^>]+>", " ");
            s = System.Net.WebUtility.HtmlDecode(s);
            return Regex.Replace(s, @"\s+", " ").Trim();
        }

        // ---------- Поиск по перечню (левое окно) ----------

        private void TxtSearchDocs_TextChanged(object sender, TextChangedEventArgs e)
        {
            ApplyDocFilter(selectFirst: false);
            MirrorSearchToDocument();
        }

        /// <summary>Замечания 2 (23.10.2026, доп.): контекст поиска, введённый в левой части окна,
        /// ВСЕГДА переносится в поле поиска правой части — старый контекст правой части стирается
        /// и заменяется контекстом из левой. Пустой левый контекст очищает и правое поле.</summary>
        private void MirrorSearchToDocument()
        {
            try
            {
                if (TxtSearchDocs == null || TxtSearchDoc == null) return;
                string left = TxtSearchDocs.Text ?? "";
                if (string.Equals(TxtSearchDoc.Text, left, StringComparison.Ordinal)) return;
                TxtSearchDoc.Text = left;
                Journal.Log("INFO", $"docviewer_search_mirrored len={left.Length}");
            }
            catch (Exception ex)
            {
                Journal.Log("ERROR", "docviewer_search_mirror: " + ex.Message);
            }
        }

        /// <summary>Инвариант замечаний 2: старый контекст правой панели стирается и заменяется
        /// контекстом из левой панели (в том числе при пустом левом контексте).</summary>
        public bool MirrorSearchOk(out string detail)
        {
            string left = TxtSearchDocs.Text;
            string right = TxtSearchDoc.Text;

            // 1. Непустой левый контекст заменяет старый контекст правой панели.
            TxtSearchDoc.Text = "старый-контекст";
            TxtSearchDocs.Text = "новый-контекст";
            string replaced = TxtSearchDoc.Text;

            // 2. Пустой левый контекст очищает поле правой панели.
            TxtSearchDocs.Text = "";
            string cleared = TxtSearchDoc.Text;

            // Восстанавливаем состояние, которое было до проверки.
            TxtSearchDocs.Text = left;
            TxtSearchDoc.Text = right;

            bool ok = replaced == "новый-контекст" && cleared == "";
            detail = $"правый контекст заменён на «{replaced}», пустой левый очистил правое поле («{cleared}»)";
            return ok;
        }

        private void ChkStrictDocs_Click(object sender, RoutedEventArgs e) =>
            ApplyDocFilter(selectFirst: false);

        private void BtnClearDocsSearch_Click(object sender, RoutedEventArgs e)
        {
            TxtSearchDocs.Text = "";
            ApplyDocFilter(selectFirst: true);
        }

        /// <summary>Фильтр перечня: замечание 3 (23.10.2026) — поиск идёт по всему тексту документа
        /// (наименование + содержимое md/html), а не только по наименованию; строгий режим —
        /// точное совпадение подстроки с учётом регистра.</summary>
        private void ApplyDocFilter(bool selectFirst)
        {
            string q = (TxtSearchDocs?.Text ?? "").Trim();
            bool strict = ChkStrictDocs?.IsChecked == true;
            string? keepKey = (GridDocs.SelectedItem as DocItem)?.Key;

            if (q.Length == 0) _docs = new List<DocItem>(_allDocs);
            else
            {
                var cmp = strict ? StringComparison.Ordinal : StringComparison.CurrentCultureIgnoreCase;
                _docs = _allDocs.Where(d =>
                    (d.Title ?? "").IndexOf(q, cmp) >= 0 ||
                    d.ContentText().IndexOf(q, cmp) >= 0).ToList();
            }

            GridDocs.ItemsSource = _docs;
            TxtDocsCount.Text = q.Length == 0
                ? $"Документов: {_docs.Count}"
                : $"Показано: {_docs.Count} из {_allDocs.Count} (поиск по наименованию и тексту)";

            if (_docs.Count == 0)
            {
                ClearDocument();
                return;
            }

            DocItem? sel = null;
            if (!selectFirst && keepKey != null)
                sel = _docs.FirstOrDefault(d => string.Equals(d.Key, keepKey, StringComparison.OrdinalIgnoreCase));
            sel ??= _docs[0];
            GridDocs.SelectedItem = sel;
            GridDocs.ScrollIntoView(sel);
            if (ReferenceEquals(sel, GridDocs.SelectedItem)) ShowDocument(sel);
        }

        // ---------- Показ документа (правое окно) ----------

        private void GridDocs_SelectionChanged(object sender, SelectionChangedEventArgs e)
        {
            if (GridDocs.SelectedItem is DocItem d) ShowDocument(d);
        }

        private static bool FileOk(string? p) => !string.IsNullOrEmpty(p) && File.Exists(p);

        private void ShowDocument(DocItem? d)
        {
            if (d == null) { ClearDocument(); return; }

            bool changed = !string.Equals(d.Key, _shownKey, StringComparison.OrdinalIgnoreCase);
            _shownKey = d.Key;
            _curPdf = d.Pdf; _curHtml = d.Html; _curMd = d.Md;
            if (changed) { _shownPdf = _shownHtml = _shownMd = false; }

            UpdateInfoBox(TxtPdfPath, TxtPdfSize, TxtPdfCreated, TxtPdfModified, d.Pdf);
            UpdateInfoBox(TxtHtmlPath, TxtHtmlSize, TxtHtmlCreated, TxtHtmlModified, d.Html);
            UpdateInfoBox(TxtMdPath, TxtMdSize, TxtMdCreated, TxtMdModified, d.Md);

            UpdateTabVisibility();

            string fmts = d.Formats.Length > 0 ? d.Formats : "нет";
            TxtStatus.Text = $"{d.Title} — доступные форматы: {fmts}";
            TxtSearchInfo.Text = "";
            if (!changed) return;

            // Уже инициализированные просмотрщики получают документ сразу;
            // просмотрщик выбранного таба при необходимости инициализируется и показывает документ.
            if (WvPdf.CoreWebView2 != null) LoadInto(WvPdf, d.Pdf, false);
            if (WvHtml.CoreWebView2 != null) LoadInto(WvHtml, d.Html, false);
            if (WvMd.CoreWebView2 != null) LoadInto(WvMd, d.Md, true);
            _ = EnsureAndLoadSelectedAsync();
        }

        private void ClearDocument()
        {
            _shownKey = null;
            _shownPdf = _shownHtml = _shownMd = false;
            _curPdf = _curHtml = _curMd = null;
            UpdateInfoBox(TxtPdfPath, TxtPdfSize, TxtPdfCreated, TxtPdfModified, null);
            UpdateInfoBox(TxtHtmlPath, TxtHtmlSize, TxtHtmlCreated, TxtHtmlModified, null);
            UpdateInfoBox(TxtMdPath, TxtMdSize, TxtMdCreated, TxtMdModified, null);
            TiPdf.Visibility = Visibility.Collapsed;
            TiHtml.Visibility = Visibility.Collapsed;
            TiMd.Visibility = Visibility.Collapsed;
            Tabs.Visibility = Visibility.Collapsed;
            NoFormatPanel.Visibility = Visibility.Visible;
            TxtNoFormat.Text = "Документы не найдены: в каталоге нет файлов .md, .html или .pdf либо поиск ничего не выбрал.";
            TxtSearchInfo.Text = "";
        }

        /// <summary>Правило замечания 2: формат доступен, только если файл реально существует.</summary>
        private static string VisibleFormats(string? pdf, string? html, string? md)
        {
            var f = new List<string>();
            if (FileOk(pdf)) f.Add("pdf");
            if (FileOk(html)) f.Add("html");
            if (FileOk(md)) f.Add("md");
            return string.Join(" ", f);
        }

        /// <summary>Показываем только те табы, для которых у документа реально есть файл (замечание 2).</summary>
        private void UpdateTabVisibility()
        {
            string vis = VisibleFormats(_curPdf, _curHtml, _curMd);
            bool hasPdf = vis.Contains("pdf"), hasHtml = vis.Contains("html"), hasMd = vis.Contains("md");
            TiPdf.Visibility = hasPdf ? Visibility.Visible : Visibility.Collapsed;
            TiHtml.Visibility = hasHtml ? Visibility.Visible : Visibility.Collapsed;
            TiMd.Visibility = hasMd ? Visibility.Visible : Visibility.Collapsed;

            bool any = hasPdf || hasHtml || hasMd;
            Tabs.Visibility = any ? Visibility.Visible : Visibility.Collapsed;
            NoFormatPanel.Visibility = any ? Visibility.Collapsed : Visibility.Visible;
            if (!any)
            {
                TxtNoFormat.Text = "Для выбранного документа нет ни одного доступного формата (pdf, html, md). Выберите другой документ в левом перечне.";
                return;
            }
            var cur = Tabs.SelectedItem as TabItem;
            if (cur == null || cur.Visibility != Visibility.Visible)
                Tabs.SelectedItem = hasPdf ? TiPdf : (hasHtml ? TiHtml : TiMd);
        }

        private static void UpdateInfoBox(TextBox path, TextBox size, TextBox created, TextBox modified, string? file)
        {
            if (!FileOk(file))
            {
                path.Text = "— (формат отсутствует)";
                size.Text = "—";
                created.Text = "—";
                modified.Text = "—";
                return;
            }
            try
            {
                var fi = new FileInfo(file!);
                path.Text = file;
                size.Text = fi.Length.ToString("N0") + " байт";
                created.Text = fi.CreationTime.ToString("yyyy-MM-dd HH:mm");
                modified.Text = fi.LastWriteTime.ToString("yyyy-MM-dd HH:mm");
            }
            catch (Exception ex)
            {
                path.Text = file;
                size.Text = "—";
                created.Text = "—";
                modified.Text = "—";
                Journal.Log("ERROR", $"docviewer_fileinfo {file}: {ex.Message}");
            }
        }

        private void LoadInto(WebView2 wv, string? path, bool renderMarkdown)
        {
            try
            {
                if (wv.CoreWebView2 == null) return;
                if (!FileOk(path)) return;
                if (renderMarkdown)
                {
                    wv.CoreWebView2.NavigateToString(MarkdownToHtml(File.ReadAllText(path!)));
                    _shownMd = true;
                }
                else
                {
                    wv.CoreWebView2.Navigate(new Uri(path!).AbsoluteUri);
                    if (ReferenceEquals(wv, WvPdf)) _shownPdf = true;
                    else _shownHtml = true;
                }
            }
            catch (Exception ex)
            {
                TxtStatus.Text = "Ошибка отображения: " + ex.Message;
                Journal.Log("ERROR", $"docviewer_show {path}: {ex.Message}");
            }
        }

        // ---------- Поиск по тексту документа (правое окно) ----------

        private void TxtSearchDoc_KeyDown(object sender, KeyEventArgs e)
        {
            if (e.Key == Key.Enter)
            {
                bool back = (Keyboard.Modifiers & ModifierKeys.Shift) == ModifierKeys.Shift;
                _ = SearchInViewerAsync(back ? -1 : 1);
                e.Handled = true;
            }
        }

        private async void BtnSearchNext_Click(object sender, RoutedEventArgs e) => await SearchInViewerAsync(1);
        private async void BtnSearchPrev_Click(object sender, RoutedEventArgs e) => await SearchInViewerAsync(-1);

        /// <summary>Поиск по тексту открытого документа. Строгий режим — с учётом регистра.</summary>
        private async System.Threading.Tasks.Task SearchInViewerAsync(int direction)
        {
            if (_closed) return;
            string q = (TxtSearchDoc?.Text ?? "").Trim();
            if (q.Length == 0)
            {
                TxtSearchInfo.Text = "Введите текст для поиска.";
                return;
            }
            bool strict = ChkStrictDoc?.IsChecked == true;
            var tab = Tabs.SelectedItem as TabItem;
            if (tab == null) { TxtSearchInfo.Text = "Документ не выбран."; return; }

            if (ReferenceEquals(tab, TiPdf))
            {
                // Встроенный PDF-просмотрщик Edge — отдельный документ, скрипту недоступен.
                TxtSearchInfo.Text = "В PDF поиск по тексту недоступен — нажмите Ctrl+F в окне просмотра.";
                Journal.Log("INFO", "docviewer_search_pdf_unavailable");
                return;
            }

            var wv = ReferenceEquals(tab, TiHtml) ? WvHtml : WvMd;
            if (wv.CoreWebView2 == null) { TxtSearchInfo.Text = "Просмотрщик ещё не готов."; return; }

            try
            {
                string raw = await wv.CoreWebView2.ExecuteScriptAsync(BuildFindScript(q, strict, direction));
                string res = (raw ?? "").Trim();
                if (res.StartsWith("\"") && res.EndsWith("\"") && res.Length >= 2)
                    res = JsonSerializer.Deserialize<string>(res) ?? "";
                if (res.StartsWith("ERR|"))
                {
                    TxtSearchInfo.Text = "Ошибка поиска: " + res.Substring(4);
                    Journal.Log("ERROR", "docviewer_search: " + res);
                    return;
                }
                var parts = res.Split('|');
                if (parts.Length == 2 && int.TryParse(parts[0], out int total) && int.TryParse(parts[1], out int idx) && total > 0)
                    TxtSearchInfo.Text = $"Найдено: {total} — совпадение {idx}";
                else
                    TxtSearchInfo.Text = $"Не найдено: «{q}»";
                Journal.Log("INFO", $"docviewer_search q={q} strict={strict} result={res}");
            }
            catch (Exception ex)
            {
                TxtSearchInfo.Text = "Ошибка поиска: " + ex.Message;
                Journal.Log("ERROR", "docviewer_search_ex: " + ex.Message);
            }
        }

        /// <summary>JS-поиск с подсветкой всех совпадений и прокруткой к текущему.</summary>
        private static string BuildFindScript(string query, bool strict, int direction)
        {
            string qj = JsonSerializer.Serialize(query);
            return @"(function(){
  var q = " + qj + @";
  var strict = " + (strict ? "true" : "false") + @";
  var dir = " + (direction < 0 ? "-1" : "1") + @";
  try {
    if (!document.body) { return '0|0'; }
    var old = document.querySelectorAll('mark.__gf');
    for (var i = 0; i < old.length; i++) {
      var p = old[i].parentNode;
      if (p) { p.replaceChild(document.createTextNode(old[i].textContent), old[i]); }
    }
    document.body.normalize();
    if (!q) { return '0|0'; }
    var key = q + '|' + strict;
    if (window.__gfKey !== key) { window.__gfKey = key; window.__gfIdx = 0; }
    var needle = strict ? q : q.toLowerCase();
    var walker = document.createTreeWalker(document.body, NodeFilter.SHOW_TEXT, null);
    var nodes = [];
    while (walker.nextNode()) { nodes.push(walker.currentNode); }
    for (var n = 0; n < nodes.length; n++) {
      var node = nodes[n];
      if (!node.nodeValue || !node.parentNode) { continue; }
      var tag = node.parentNode.nodeName;
      if (tag === 'SCRIPT' || tag === 'STYLE' || tag === 'NOSCRIPT' || tag === 'MARK') { continue; }
      var hay = strict ? node.nodeValue : node.nodeValue.toLowerCase();
      var pos = [], p2 = hay.indexOf(needle);
      while (p2 >= 0) { pos.push(p2); p2 = hay.indexOf(needle, p2 + needle.length); }
      if (!pos.length) { continue; }
      var frag = document.createDocumentFragment();
      var last = 0;
      for (var k = 0; k < pos.length; k++) {
        if (pos[k] > last) { frag.appendChild(document.createTextNode(node.nodeValue.substring(last, pos[k]))); }
        var m = document.createElement('mark');
        m.className = '__gf';
        m.textContent = node.nodeValue.substring(pos[k], pos[k] + q.length);
        frag.appendChild(m);
        last = pos[k] + q.length;
      }
      if (last < node.nodeValue.length) { frag.appendChild(document.createTextNode(node.nodeValue.substring(last))); }
      node.parentNode.replaceChild(frag, node);
    }
    var marks = document.querySelectorAll('mark.__gf');
    if (!marks.length) { window.__gfIdx = 0; return '0|0'; }
    var idx = window.__gfIdx || 0;
    idx = ((idx % marks.length) + marks.length) % marks.length;
    for (var j = 0; j < marks.length; j++) {
      marks[j].style.background = '#FFE066';
      marks[j].style.outline = '1px solid #C9A227';
    }
    var cur = marks[idx];
    cur.style.background = '#FF8A3D';
    if (cur.scrollIntoView) { cur.scrollIntoView({ block: 'center' }); }
    window.__gfIdx = (idx + dir + marks.length) % marks.length;
    return marks.length + '|' + (idx + 1);
  } catch (err) { return 'ERR|' + err.message; }
})();";
        }

        // ---------- открытие в системе / VS Code ----------

        private void BtnOpenSystem_Click(object sender, RoutedEventArgs e) =>
            OpenExternal(_curPdf ?? _curHtml ?? _curMd);

        private void PdfPath_DoubleClick(object sender, MouseButtonEventArgs e) => OpenExternal(_curPdf);
        private void HtmlPath_DoubleClick(object sender, MouseButtonEventArgs e) => OpenExternal(_curHtml);
        private void MdPath_DoubleClick(object sender, MouseButtonEventArgs e) => OpenExternal(_curMd);

        private void OpenExternal(string? path)
        {
            if (!FileOk(path))
            {
                TxtStatus.Text = "Файл не найден.";
                return;
            }
            try
            {
                Process.Start(new ProcessStartInfo(path!) { UseShellExecute = true });
                TxtStatus.Text = "Открыто в системе: " + path;
            }
            catch (Exception ex)
            {
                TxtStatus.Text = "Ошибка открытия: " + ex.Message;
                Journal.Log("ERROR", "docviewer_open_external: " + ex.Message);
            }
        }

        private void BtnOpenCode_Click(object sender, RoutedEventArgs e)
        {
            string? p = _curMd ?? _curHtml ?? _curPdf;
            if (!FileOk(p)) { TxtStatus.Text = "Файл не найден."; return; }
            try
            {
                Process.Start(new ProcessStartInfo("code", "\"" + p + "\"") { UseShellExecute = true });
                TxtStatus.Text = "Открыто в VS Code: " + p;
            }
            catch (Exception ex)
            {
                TxtStatus.Text = "VS Code не запущен: " + ex.Message;
                Journal.Log("ERROR", "docviewer_open_code: " + ex.Message);
            }
        }

        private void BtnClose_Click(object sender, RoutedEventArgs e) => Close();

        // ---------- Шапка окна (безрамочный режим, СТАНДАРТ2 §5) ----------

        private void TitleBar_MouseDown(object sender, MouseButtonEventArgs e)
        {
            if (e.ClickCount == 2) { ToggleMax(); return; }
            if (e.LeftButton == MouseButtonState.Pressed)
            {
                try { DragMove(); } catch { }
            }
        }

        private void WinMin_Click(object sender, RoutedEventArgs e) => WindowState = WindowState.Minimized;
        private void WinMax_Click(object sender, RoutedEventArgs e) => ToggleMax();
        private void WinClose_Click(object sender, RoutedEventArgs e) => Close();

        private void ToggleMax() =>
            WindowState = WindowState == WindowState.Maximized ? WindowState.Normal : WindowState.Maximized;

        // ---------- Окно: овальные края (СТАНДАРТ2 §4) ----------

        // Замечание 1 (23.10.2026): жёсткие (квадратные) углы окна оставались потому, что
        // регион окна удалялся сразу после SetWindowRgn. По документации Microsoft регион,
        // принятый SetWindowRgn, ПЕРЕХОДИТ В СОБСТВЕННОСТЬ СИСТЕМЫ — DeleteObject после
        // успешного вызова разрушает клип, и окно снова рисуется прямоугольником
        // (видна овальная рамка Border, но углы самого окна — квадратные).
        // Дополнительно: размеры пересчитываются из DIP в физические пиксели (DPI), регион
        // пересчитывается при загрузке, изменении размера и смене состояния окна,
        // а на Windows 11 запрашивается штатное DWM-скругление.
        private const int CornerRadiusPx = 18;   // СТАНДАРТ2 §4: радиус 18 px

        [DllImport("gdi32.dll")]
        private static extern IntPtr CreateRoundRectRgn(int nLeftRect, int nTopRect,
            int nRightRect, int nBottomRect, int nWidthEllipse, int nHeightEllipse);
        [DllImport("user32.dll")]
        private static extern int SetWindowRgn(IntPtr hWnd, IntPtr hRgn, bool bRedraw);
        [DllImport("gdi32.dll")]
        private static extern bool DeleteObject(IntPtr hObject);
        [DllImport("dwmapi.dll")]
        private static extern int DwmSetWindowAttribute(IntPtr hwnd, int attr, ref int value, int size);

        private const int DWMWA_WINDOW_CORNER_PREFERENCE = 33;
        private const int DWMWCP_ROUND = 2;
        private const int DWMWA_NCRENDERING_POLICY = 2;
        private const int DWMNCRP_DISABLED = 1;

        /// <summary>Замечание 4 (23.10.2026): DWM рисовал у окна прямоугольную рамку/тень (6 px)
        /// по краям — окно без прозрачности (AllowsTransparency=False, иначе не работает WebView2)
        /// имеет стиль WS_THICKFRAME, поэтому DWM добавляет ему рамку. Именно эта рамка показывала
        /// «жёсткие квадратные углы» вокруг овальной границы Border (регион SetWindowRgn её не режет,
        /// так как рамку рисует композитор DWM отдельно). Отключаем отрисовку non-client области DWM —
        /// рамка и её квадратные углы исчезают, видимой формой окна остаётся овальный регион окна.
        /// Стиль WS_THICKFRAME сохраняется, поэтому изменение размера продолжает работать штатно.</summary>
        private void SuppressDwmFrame(IntPtr hwnd)
        {
            try
            {
                int ncrp = DWMNCRP_DISABLED;
                DwmSetWindowAttribute(hwnd, DWMWA_NCRENDERING_POLICY, ref ncrp, sizeof(int));
            }
            catch (Exception ex)
            {
                Journal.Log("ERROR", "docviewer_suppress_frame: " + ex.Message);
            }
        }

        private void Window_SizeChanged(object sender, SizeChangedEventArgs e) => ApplyRoundedRegion();

        protected override void OnStateChanged(EventArgs e)
        {
            base.OnStateChanged(e);
            ApplyRoundedRegion();
        }

        protected override void OnDpiChanged(DpiScale oldDpi, DpiScale newDpi)
        {
            base.OnDpiChanged(oldDpi, newDpi);
            ApplyRoundedRegion();
        }

        /// <summary>Скругляет окно физически (регион окна). Возвращает true, если регион применён.</summary>
        private bool ApplyRoundedRegion()
        {
            try
            {
                IntPtr hwnd = new WindowInteropHelper(this).Handle;
                if (hwnd == IntPtr.Zero) return false;

                // Замечание 4: убираем прямоугольную рамку/тень DWM (иначе видны жёсткие углы).
                SuppressDwmFrame(hwnd);

                // Windows 11: штатное сглаженное скругление силами DWM (на Windows 10 вернёт ошибку —
                // это ожидаемо и не влияет на работу: остаётся регион окна).
                try
                {
                    int pref = DWMWCP_ROUND;
                    DwmSetWindowAttribute(hwnd, DWMWA_WINDOW_CORNER_PREFERENCE, ref pref, sizeof(int));
                }
                catch { }

                if (WindowState == WindowState.Maximized)
                {
                    SetWindowRgn(hwnd, IntPtr.Zero, true);   // развёрнутое окно — прямоугольник
                    return false;
                }

                DpiScale dpi = VisualTreeHelper.GetDpi(this);
                int w = (int)Math.Ceiling(ActualWidth * dpi.DpiScaleX) + 1;
                int h = (int)Math.Ceiling(ActualHeight * dpi.DpiScaleY) + 1;
                if (w <= 0 || h <= 0) return false;

                int diameter = (int)Math.Round(CornerRadiusPx * 2 * dpi.DpiScaleX);
                IntPtr hRgn = CreateRoundRectRgn(0, 0, w, h, diameter, diameter);
                if (hRgn == IntPtr.Zero) return false;

                if (SetWindowRgn(hwnd, hRgn, true) == 0)
                {
                    // Система регион не приняла — освобождаем сами.
                    DeleteObject(hRgn);
                    Journal.Log("ERROR", "docviewer_rounded_region: SetWindowRgn вернул 0");
                    return false;
                }
                // Успех: регион принадлежит системе, DeleteObject вызывать НЕЛЬЗЯ (иначе — снова квадрат).
                return true;
            }
            catch (Exception ex)
            {
                Journal.Log("ERROR", $"docviewer_rounded_region: {ex.Message}");
                return false;
            }
        }

        /// <summary>Инвариант замечания 1: окно физически скруглено (регион применён), а не только рамка Border.</summary>
        public bool RoundedWindowOk(out string detail)
        {
            IntPtr hwnd = new WindowInteropHelper(this).Handle;
            if (hwnd == IntPtr.Zero) { detail = "окно ещё не создано"; return false; }
            if (WindowState == WindowState.Maximized)
            { detail = "окно развёрнуто — скругление не требуется"; return true; }
            int type = GetWindowRgnBox(hwnd, out RECT box);
            bool ok = type != 0;   // 0 = ERROR (региона нет)
            detail = ok
                ? $"регион окна применён, тип={type}, область={box.Right - box.Left}x{box.Bottom - box.Top}"
                : "регион окна отсутствует — окно прямоугольное";
            return ok;
        }

        [StructLayout(LayoutKind.Sequential)]
        private struct RECT { public int Left, Top, Right, Bottom; }

        [DllImport("user32.dll")]
        private static extern int GetWindowRgnBox(IntPtr hWnd, out RECT rect);

        // ---------- Окно: изменение размера с любого края/угла ----------

        private const int RESIZE_MARGIN = 8;
        private const int WM_NCHITTEST = 0x0084;
        private const int HTLEFT = 10, HTRIGHT = 11, HTTOP = 12, HTTOPLEFT = 13,
            HTTOPRIGHT = 14, HTBOTTOM = 15, HTBOTTOMLEFT = 16, HTBOTTOMRIGHT = 17;

        protected override void OnSourceInitialized(EventArgs e)
        {
            base.OnSourceInitialized(e);
            if (PresentationSource.FromVisual(this) is HwndSource src)
                src.AddHook(WndProc);
            IntPtr hwnd = new WindowInteropHelper(this).Handle;
            if (hwnd != IntPtr.Zero) SuppressDwmFrame(hwnd);
        }

        private IntPtr WndProc(IntPtr hwnd, int msg, IntPtr wParam, IntPtr lParam, ref bool handled)
        {
            if (msg == WM_NCHITTEST && WindowState == WindowState.Normal)
            {
                int x = (int)(lParam.ToInt64() & 0xFFFF);
                int y = (int)((lParam.ToInt64() >> 16) & 0xFFFF);
                Point p = PointFromScreen(new Point(x, y));
                double w = ActualWidth, h = ActualHeight;
                int m = RESIZE_MARGIN;
                bool onLeft = p.X < m, onRight = p.X > w - m;
                bool onTop = p.Y < m, onBottom = p.Y > h - m;
                if (onTop && onLeft) { handled = true; return (IntPtr)HTTOPLEFT; }
                if (onTop && onRight) { handled = true; return (IntPtr)HTTOPRIGHT; }
                if (onBottom && onLeft) { handled = true; return (IntPtr)HTBOTTOMLEFT; }
                if (onBottom && onRight) { handled = true; return (IntPtr)HTBOTTOMRIGHT; }
                if (onLeft) { handled = true; return (IntPtr)HTLEFT; }
                if (onRight) { handled = true; return (IntPtr)HTRIGHT; }
                if (onTop) { handled = true; return (IntPtr)HTTOP; }
                if (onBottom) { handled = true; return (IntPtr)HTBOTTOM; }
            }
            return IntPtr.Zero;
        }

        // ---------- Проверки для автотеста ----------

        /// <summary>Инвариант замечания 2: видимость таба совпадает с наличием файла формата.</summary>
        public bool TabsMatchFormats(out string detail)
        {            var pairs = new (TabItem tab, string? path)[]
            {
                (TiPdf, _curPdf), (TiHtml, _curHtml), (TiMd, _curMd)
            };
            int visible = 0;
            foreach (var (tab, path) in pairs)
            {
                bool has = FileOk(path);
                bool vis = tab.Visibility == Visibility.Visible;
                if (has) visible++;
                if (has != vis)
                {
                    detail = $"таб «{tab.Header}»: файл={has}, видим={vis}";
                    return false;
                }
            }
            detail = $"видимых табов {visible} из 3 — совпадают с наличием форматов";
            return true;
        }

        /// <summary>Правило замечания 2 на синтетических наборах форматов + сверка с живым окном.</summary>
        public bool TabRulesOk(out string detail)
        {            string onlyMd = VisibleFormats(null, null, _curMd);
            string onlyPdf = VisibleFormats(_curPdf, null, null);
            string none = VisibleFormats(null, null, null);
            var actual = new List<string>();
            if (TiPdf.Visibility == Visibility.Visible) actual.Add("pdf");
            if (TiHtml.Visibility == Visibility.Visible) actual.Add("html");
            if (TiMd.Visibility == Visibility.Visible) actual.Add("md");
            string live = string.Join(" ", actual);
            string expected = VisibleFormats(_curPdf, _curHtml, _curMd);
            bool ok = onlyMd == "md" && onlyPdf == "pdf" && none.Length == 0 && live == expected;
            detail = $"только md→«{onlyMd}», только pdf→«{onlyPdf}», без форматов→«{none}», " +
                     $"в окне «{live}» (ожидалось «{expected}»)";
            return ok;
        }

        // ---------- Команды автотеста для окна документов ----------

        /// <summary>Выбрать видимый таб по заголовку формата (pdf/html/md).</summary>
        public void AutotestSelectTab(string header)
        {
            foreach (var it in Tabs.Items)
            {
                if (it is TabItem ti && ti.Visibility == Visibility.Visible &&
                    string.Equals(ti.Header as string ?? "", header, StringComparison.OrdinalIgnoreCase))
                {
                    Tabs.SelectedItem = ti;
                    return;
                }
            }
        }

        /// <summary>Выполнить поиск по тексту документа (как нажатие «Найти»).</summary>
        public void AutotestSearch(string query)
        {
            TxtSearchDoc.Text = query;
            _ = SearchInViewerAsync(1);
        }

        /// <summary>Поиск по самому длинному слову наименования выбранного документа —
        /// слово гарантированно присутствует в его тексте.</summary>
        public string AutotestSearchTitle()
        {
            string title = (GridDocs.SelectedItem as DocItem)?.Title ?? "";
            string word = title.Split(new[] { ' ', ',', '.', ':', ';', '—', '-', '(', ')', '/', '«', '»' },
                                      StringSplitOptions.RemoveEmptyEntries)
                              .OrderByDescending(w => w.Length)
                              .FirstOrDefault() ?? "";
            if (word.Length < 4 && title.Length > 0) word = title;
            AutotestSearch(word);
            return word;
        }

        /// <summary>Применить фильтр перечня документов; возвращает число строк после фильтра.</summary>
        public int AutotestFilter(string query)
        {
            TxtSearchDocs.Text = query;
            ApplyDocFilter(selectFirst: true);
            return GridDocs.Items.Count;
        }

        public string SearchInfo => TxtSearchInfo.Text;
        public int FilteredCount => GridDocs.Items.Count;

        /// <summary>Диагностика просмотрщиков (для автотеста и разбора ОБР).</summary>
        public async System.Threading.Tasks.Task<string> DiagnoseAsync()
        {
            var sb = new StringBuilder();
            var items = new (string name, WebView2 wv)[] { ("pdf", WvPdf), ("html", WvHtml), ("md", WvMd) };
            foreach (var (name, wv) in items)
            {
                if (wv.CoreWebView2 == null) { sb.Append(name).Append("=не готов; "); continue; }
                string len;
                try
                {
                    len = await wv.CoreWebView2.ExecuteScriptAsync(
                        "document.documentElement ? document.documentElement.outerHTML.length : -1");
                }
                catch (Exception ex) { len = "ERR:" + ex.Message; }
                sb.Append(name).Append("=src:").Append(wv.Source)
                  .Append("|title:").Append(wv.CoreWebView2.DocumentTitle)
                  .Append("|htmlLen:").Append(len).Append("; ");
            }
            return sb.ToString();
        }

        /// <summary>Инвариант замечания 3: содержимое выбранного таба загружено без действий пользователя.</summary>
        public bool InstantViewOk(out string detail)
        {
            var tab = Tabs.SelectedItem as TabItem;
            if (tab == null) { detail = "нет выбранного таба"; return false; }
            var wv = ViewerOf(tab);
            if (wv == null || wv.CoreWebView2 == null)
            {
                detail = $"таб «{tab.Header}»: просмотрщик WebView2 не готов";
                return false;
            }
            bool shown = ReferenceEquals(tab, TiPdf) ? _shownPdf
                       : ReferenceEquals(tab, TiHtml) ? _shownHtml
                       : ReferenceEquals(tab, TiMd) ? _shownMd : false;
            detail = shown
                ? $"таб «{tab.Header}»: содержимое загружено сразу при выборе документа"
                : $"таб «{tab.Header}»: содержимое не загружено";
            return shown;
        }

        /// <summary>Инвариант замечания 3 (23.10.2026): поиск в левой панели находит документ
        /// по тексту его содержимого, даже если искомое слово отсутствует в наименовании.</summary>
        public bool LeftSearchByContentOk(out string detail)
        {
            string saved = TxtSearchDocs.Text ?? "";
            bool ok = false;
            detail = "нет документа, пригодного для проверки";
            try
            {
                foreach (var d in _allDocs)
                {
                    string content = d.ContentText();
                    if (content.Length < 200) continue;
                    string title = d.Title ?? "";
                    foreach (Match m in Regex.Matches(content, @"[A-Za-zА-Яа-я0-9_]{10,}"))
                    {
                        string w = m.Value;
                        if (title.IndexOf(w, StringComparison.CurrentCultureIgnoreCase) >= 0) continue;
                        TxtSearchDocs.Text = w;   // TextChanged применит фильтр
                        bool found = _docs.Any(x =>
                            string.Equals(x.Key, d.Key, StringComparison.OrdinalIgnoreCase));
                        if (found)
                        {
                            ok = true;
                            detail = $"слово «{w}» из текста документа «{d.Title}» найдено поиском " +
                                     $"левой панели (в наименовании его нет)";
                        }
                        break;
                    }
                    if (ok) break;
                }
            }
            catch (Exception ex) { detail = "ошибка проверки: " + ex.Message; }
            TxtSearchDocs.Text = saved;
            return ok;
        }

        // ---------- минимальный Markdown -> HTML (для предпросмотра) ----------

        private static string MarkdownToHtml(string md)
        {
            var sb = new StringBuilder();
            sb.Append("<!DOCTYPE html><html><head><meta charset='utf-8'><style>");
            sb.Append("body{font-family:'Segoe UI',Arial,sans-serif;font-size:14px;color:#1A202C;line-height:1.55;margin:18px;background:#fff}");
            sb.Append("h1,h2,h3,h4{color:#1A3A60;margin:1.1em 0 .5em}h1{border-bottom:2px solid #E2E8F0;padding-bottom:.3em}");
            sb.Append("code{background:#F1F5F9;padding:1px 5px;border-radius:4px;font-family:Consolas,monospace;font-size:13px}");
            sb.Append("pre{background:#F8FAFC;border:1px solid #E2E8F0;border-radius:8px;padding:10px;overflow:auto}");
            sb.Append("pre code{background:none;padding:0}");
            sb.Append("table{border-collapse:collapse;margin:.8em 0}th,td{border:1px solid #CBD5E0;padding:5px 9px}th{background:#EDF2F7}");
            sb.Append("blockquote{border-left:4px solid #CBD5E0;margin:.6em 0;padding:.2em 12px;color:#4A5568}");
            sb.Append("a{color:#1A4A7A}hr{border:none;border-top:1px solid #E2E8F0;margin:1em 0}");
            sb.Append("</style></head><body>");

            var lines = md.Replace("\r\n", "\n").Replace('\r', '\n').Split('\n');
            bool inCode = false, inTable = false;
            var tableBuf = new List<string>();
            foreach (var raw in lines)
            {
                string line = raw;
                if (line.TrimStart().StartsWith("```"))
                {
                    if (!inCode) { sb.Append("<pre><code>"); inCode = true; }
                    else { sb.Append("</code></pre>"); inCode = false; }
                    continue;
                }
                if (inCode) { sb.Append(Escape(line)).Append('\n'); continue; }

                if (line.TrimStart().StartsWith("|"))
                {
                    if (!inTable) { inTable = true; tableBuf.Clear(); }
                    tableBuf.Add(line);
                    continue;
                }
                else if (inTable)
                {
                    FlushTable(sb, tableBuf); inTable = false;
                }

                string t = line.TrimEnd();
                if (t.Trim().Length == 0) { sb.Append("<p></p>"); continue; }
                if (t.StartsWith("#### ")) sb.Append("<h4>").Append(Inline(t.Substring(5))).Append("</h4>");
                else if (t.StartsWith("### ")) sb.Append("<h3>").Append(Inline(t.Substring(4))).Append("</h3>");
                else if (t.StartsWith("## ")) sb.Append("<h2>").Append(Inline(t.Substring(3))).Append("</h2>");
                else if (t.StartsWith("# ")) sb.Append("<h1>").Append(Inline(t.Substring(2))).Append("</h1>");
                else if (t.StartsWith("> ")) sb.Append("<blockquote>").Append(Inline(t.Substring(2))).Append("</blockquote>");
                else if (t.StartsWith("- ") || t.StartsWith("* ")) sb.Append("<li>").Append(Inline(t.Substring(2))).Append("</li>");
                else if (t.Trim() == "---" || t.Trim() == "***") sb.Append("<hr/>");
                else sb.Append("<p>").Append(Inline(t)).Append("</p>");
            }
            if (inTable) FlushTable(sb, tableBuf);
            if (inCode) sb.Append("</code></pre>");
            sb.Append("</body></html>");
            return sb.ToString();
        }

        private static void FlushTable(StringBuilder sb, List<string> rows)
        {
            if (rows.Count == 0) return;
            sb.Append("<table>");
            bool first = true;
            foreach (var r in rows)
            {
                string cells = r.Trim().Trim('|');
                if (Regex.IsMatch(cells, @"^\s*[-: ]+(\|\s*[-: ]+)*\s*$")) continue;
                sb.Append("<tr>");
                foreach (var c in cells.Split('|'))
                {
                    string cell = Inline(c.Trim());
                    sb.Append(first ? $"<th>{cell}</th>" : $"<td>{cell}</td>");
                }
                sb.Append("</tr>");
                first = false;
            }
            sb.Append("</table>");
        }

        private static string Inline(string s)
        {
            s = Escape(s);
            s = Regex.Replace(s, @"\*\*(.+?)\*\*", "<b>$1</b>");
            s = Regex.Replace(s, @"`([^`]+)`", "<code>$1</code>");
            s = Regex.Replace(s, @"\[([^\]]+)\]\(([^)]+)\)", "<a href='$2'>$1</a>");
            return s;
        }

        private static string Escape(string s) =>
            s.Replace("&", "&amp;").Replace("<", "&lt;").Replace(">", "&gt;");
    }

    public class DocItem
    {
        public string Key { get; set; } = "";
        public string BaseName { get; set; } = "";
        public string Title { get; set; } = "";
        public string RelDir { get; set; } = "";
        public string Modified { get; set; } = "";
        public string? Md { get; set; }
        public string? Html { get; set; }
        public string? Pdf { get; set; }

        private string? _contentCache;

        /// <summary>Текст документа для поиска по содержимому (замечание 3, 23.10.2026):
        /// md — как есть, html — без тегов, скриптов и стилей. Результат кэшируется.</summary>
        public string ContentText()
        {
            if (_contentCache != null) return _contentCache;
            string text = "";
            try
            {
                if (!string.IsNullOrEmpty(Md) && File.Exists(Md))
                {
                    text = File.ReadAllText(Md!);
                }
                else if (!string.IsNullOrEmpty(Html) && File.Exists(Html))
                {
                    string html = File.ReadAllText(Html!);
                    html = Regex.Replace(html, @"<script[^>]*>.*?</script>", " ",
                        RegexOptions.IgnoreCase | RegexOptions.Singleline);
                    html = Regex.Replace(html, @"<style[^>]*>.*?</style>", " ",
                        RegexOptions.IgnoreCase | RegexOptions.Singleline);
                    text = Regex.Replace(html, "<[^>]+>", " ");
                    text = System.Net.WebUtility.HtmlDecode(text);
                }
            }
            catch { text = ""; }
            _contentCache = text;
            return text;
        }

        public string Formats
        {
            get
            {
                var f = new List<string>();
                if (Pdf != null) f.Add("pdf");
                if (Html != null) f.Add("html");
                if (Md != null) f.Add("md");
                return string.Join(" ", f);
            }
        }

        /// <summary>Подсказка строки: папка, форматы и дата изменения (убраны из видимых колонок).</summary>
        public string RowTip =>
            "Наименование: " + Title + "\n" +
            "Файл: " + BaseName + "\n" +
            "Папка: " + (string.IsNullOrEmpty(RelDir) ? "." : RelDir) + "\n" +
            "Форматы: " + (Formats.Length > 0 ? Formats : "нет") + "\n" +
            "Изменён: " + Modified;
    }
}
