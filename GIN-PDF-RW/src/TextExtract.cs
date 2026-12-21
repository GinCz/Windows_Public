using System;
using System.Collections.Generic;
using System.Globalization;
using System.IO;
using System.IO.Compression;
using System.Text;

namespace GinPdfRw
{
    public class PdfTextWord
    {
        public string Text;
        public double X, Y, W, H;   // PDF points, origin top-left of the page
        public double FontPt;
    }

    public class PdfTextLine
    {
        public string Text;
        public double X, Y, W, H;   // PDF points, origin top-left of the page
        public double FontPt;
    }

    public class PdfPageText
    {
        public double PageWidth, PageHeight;
        public List<PdfTextWord> Words = new List<PdfTextWord>();
        public List<PdfTextLine> Lines = new List<PdfTextLine>();
    }

    public static class TextExtract
    {
        public static PdfPageText Extract(string path, int pageIndex)
        {
            var result = new PdfPageText();
            if (string.IsNullOrEmpty(path) || !File.Exists(path) || pageIndex < 0) return result;

            byte[] pdf = File.ReadAllBytes(path);
            var parser = new PdfDocParser(pdf);
            parser.ExtractPage(pageIndex, result);
            return result;
        }

        private class PdfFontInfo
        {
            public bool IsType0;
            public Dictionary<int, string> ToUnicode = new Dictionary<int, string>();
            public Dictionary<int, string> Diffs = new Dictionary<int, string>();
            public string BaseEncoding = "WinAnsi";
            public double[] Widths = new double[256];
            public int FirstChar = 0;
            public int LastChar = -1;
            public double DefaultWidth = 500;
            public Dictionary<int, double> CidWidths = new Dictionary<int, double>();

            public PdfFontInfo()
            {
                for (int i = 0; i < 256; i++) Widths[i] = 500;
            }
        }

        private class PdfDocParser
        {
            private readonly byte[] data;
            private readonly Dictionary<int, int> objOffsets = new Dictionary<int, int>();
            private readonly Dictionary<int, byte[]> objStreamEntries = new Dictionary<int, byte[]>();
            private bool objStreamsLoaded = false;

            public PdfDocParser(byte[] pdfBytes)
            {
                data = pdfBytes;
                IndexObjects();
            }

            private void IndexObjects()
            {
                int len = data.Length;
                int i = 0;
                while (i < len - 6)
                {
                    if (IsDigit(data[i]) && (i == 0 || IsWhite(data[i - 1]) || data[i - 1] == '\n' || data[i - 1] == '\r'))
                    {
                        int p = i;
                        int objNum = 0;
                        while (p < len && IsDigit(data[p])) { objNum = objNum * 10 + (data[p] - '0'); p++; }
                        if (p < len && IsWhite(data[p]))
                        {
                            while (p < len && IsWhite(data[p])) p++;
                            if (p < len && IsDigit(data[p]))
                            {
                                while (p < len && IsDigit(data[p])) p++;
                                if (p < len && IsWhite(data[p]))
                                {
                                    while (p < len && IsWhite(data[p])) p++;
                                    if (p + 3 <= len && data[p] == 'o' && data[p + 1] == 'b' && data[p + 2] == 'j' &&
                                        (p + 3 == len || IsDelimOrWhite(data[p + 3])))
                                    {
                                        objOffsets[objNum] = p + 3;
                                        i = p + 3;
                                        continue;
                                    }
                                }
                            }
                        }
                    }
                    i++;
                }
            }

            private void EnsureObjStreams()
            {
                if (objStreamsLoaded) return;
                objStreamsLoaded = true;
                var keys = new List<int>(objOffsets.Keys);
                foreach (int id in keys)
                {
                    int pos = objOffsets[id];
                    string head = ReadAscii(pos, Math.Min(300, data.Length - pos));
                    if (head.IndexOf("/ObjStm", StringComparison.Ordinal) < 0) continue;
                    byte[] rawStream;
                    string dict = ReadObjectDictAndStream(pos, out rawStream);
                    if (dict == null || rawStream == null) continue;
                    if (GetNameValue(dict, "/Type") != "ObjStm") continue;
                    int n = GetIntValue(dict, "/N", 0);
                    int first = GetIntValue(dict, "/First", 0);
                    if (n <= 0 || first <= 0) continue;
                    byte[] dec = DecodeStream(dict, rawStream);
                    if (dec == null || dec.Length <= first) continue;

                    string header = Encoding.ASCII.GetString(dec, 0, Math.Min(first, dec.Length));
                    string[] parts = header.Split(new[] { ' ', '\t', '\r', '\n' }, StringSplitOptions.RemoveEmptyEntries);
                    var nums = new List<int>();
                    var offs = new List<int>();
                    for (int k = 0; k + 1 < parts.Length && nums.Count < n; k += 2)
                    {
                        int onum, ooff;
                        if (int.TryParse(parts[k], out onum) && int.TryParse(parts[k + 1], out ooff))
                        {
                            nums.Add(onum);
                            offs.Add(first + ooff);
                        }
                    }
                    for (int k = 0; k < nums.Count; k++)
                    {
                        int s0 = offs[k];
                        int s1 = (k + 1 < nums.Count) ? offs[k + 1] : dec.Length;
                        if (s0 >= 0 && s1 > s0 && s1 <= dec.Length)
                        {
                            byte[] slice = new byte[s1 - s0];
                            Buffer.BlockCopy(dec, s0, slice, 0, slice.Length);
                            objStreamEntries[nums[k]] = slice;
                        }
                    }
                }
            }

            private string GetObjectText(int objNum)
            {
                byte[] s;
                return GetObjectBytes(objNum, out s);
            }

            private string GetObjectBytes(int objNum, out byte[] streamBytes)
            {
                streamBytes = null;
                int pos;
                if (objOffsets.TryGetValue(objNum, out pos))
                {
                    return ReadObjectDictAndStream(pos, out streamBytes);
                }
                EnsureObjStreams();
                byte[] entry;
                if (objStreamEntries.TryGetValue(objNum, out entry))
                {
                    return Encoding.GetEncoding(28591).GetString(entry);
                }
                return null;
            }

            private string ReadObjectDictAndStream(int pos, out byte[] streamBytes)
            {
                streamBytes = null;
                int len = data.Length;
                int p = pos;
                while (p < len && IsWhite(data[p])) p++;
                int start = p;
                int depth = 0;
                bool inStr = false;
                bool esc = false;
                while (p < len)
                {
                    byte b = data[p];
                    if (inStr)
                    {
                        if (esc) esc = false;
                        else if (b == '\\') esc = true;
                        else if (b == ')') inStr = false;
                        p++;
                        continue;
                    }
                    if (b == '(') { inStr = true; p++; continue; }
                    if (b == '<' && p + 1 < len && data[p + 1] == '<') { depth++; p += 2; continue; }
                    if (b == '>' && p + 1 < len && data[p + 1] == '>')
                    {
                        depth--;
                        p += 2;
                        if (depth <= 0) break;
                        continue;
                    }
                    if (depth == 0 && p + 6 <= len && MatchWord(p, "endobj")) break;
                    if (depth == 0 && p + 6 <= len && MatchWord(p, "stream")) break;
                    p++;
                }

                string dictText = Encoding.GetEncoding(28591).GetString(data, start, Math.Max(0, p - start));
                int q = p;
                while (q < len && IsWhite(data[q])) q++;
                if (q + 6 <= len && data[q] == 's' && data[q + 1] == 't' && data[q + 2] == 'r' && data[q + 3] == 'e' && data[q + 4] == 'a' && data[q + 5] == 'm')
                {
                    q += 6;
                    if (q < len && data[q] == '\r') q++;
                    if (q < len && data[q] == '\n') q++;
                    int declaredLen = GetIntValue(dictText, "/Length", -1);
                    if (declaredLen > 0 && q + declaredLen <= len)
                    {
                        streamBytes = new byte[declaredLen];
                        Buffer.BlockCopy(data, q, streamBytes, 0, declaredLen);
                    }
                    else
                    {
                        int endPos = FindBytes(data, q, Encoding.ASCII.GetBytes("endstream"));
                        if (endPos > q)
                        {
                            while (endPos > q && (data[endPos - 1] == '\n' || data[endPos - 1] == '\r')) endPos--;
                            streamBytes = new byte[endPos - q];
                            Buffer.BlockCopy(data, q, streamBytes, 0, streamBytes.Length);
                        }
                    }
                }
                return dictText;
            }

            public void ExtractPage(int pageIndex, PdfPageText result)
            {
                int rootObj = FindRootObject();
                if (rootObj <= 0) return;
                string rootText = GetObjectText(rootObj);
                if (rootText == null) return;
                int pagesObj = GetRefValue(rootText, "/Pages");
                if (pagesObj <= 0) return;

                var pages = new List<PageEntry>();
                CollectPages(pagesObj, null, null, pages);
                if (pageIndex < 0 || pageIndex >= pages.Count) return;

                PageEntry pg = pages[pageIndex];
                double[] box = pg.CropBox ?? pg.MediaBox ?? new double[] { 0, 0, 595, 842 };
                double bx0 = box[0], by0 = box[1], bx1 = box[2], by1 = box[3];
                result.PageWidth = Math.Abs(bx1 - bx0);
                result.PageHeight = Math.Abs(by1 - by0);
                if (result.PageWidth <= 0) result.PageWidth = 595;
                if (result.PageHeight <= 0) result.PageHeight = 842;

                var fonts = LoadFonts(pg.ResourcesDict);
                var xobjects = LoadXObjects(pg.ResourcesDict);

                var contentRefs = GetRefsArrayOrSingle(pg.PageDict, "/Contents");
                var ms = new MemoryStream();
                foreach (int cref in contentRefs)
                {
                    byte[] raw;
                    string cdict = GetObjectBytes(cref, out raw);
                    if (raw == null) continue;
                    byte[] dec = DecodeStream(cdict ?? "", raw);
                    if (dec != null && dec.Length > 0)
                    {
                        ms.Write(dec, 0, dec.Length);
                        ms.WriteByte((byte)'\n');
                    }
                }

                byte[] allContent = ms.ToArray();
                if (allContent.Length == 0) return;

                var words = new List<PdfTextWord>();
                InterpretContent(allContent, fonts, xobjects, bx0, by0, result.PageHeight, new double[] { 1, 0, 0, 1, 0, 0 }, words, 0);

                // Sort words into reading order and merge kerned/split glyph runs into whole words
                words.Sort(delegate(PdfTextWord a, PdfTextWord b) {
                    int r = (a.Y + a.H / 2).CompareTo(b.Y + b.H / 2);
                    if (r != 0 && Math.Abs((a.Y + a.H / 2) - (b.Y + b.H / 2)) > Math.Max(a.H, b.H) * 0.45)
                        return r;
                    return a.X.CompareTo(b.X);
                });

                words = MergeAdjacentWordFragments(words);

                result.Words.AddRange(words);
                GroupWordsIntoLines(words, result.Lines);
            }

            private static List<PdfTextWord> MergeAdjacentWordFragments(List<PdfTextWord> words)
            {
                if (words == null || words.Count <= 1) return words;
                var merged = new List<PdfTextWord>(words.Count);
                PdfTextWord cur = words[0];
                for (int i = 1; i < words.Count; i++)
                {
                    PdfTextWord next = words[i];
                    double cy1 = cur.Y + cur.H / 2.0;
                    double cy2 = next.Y + next.H / 2.0;
                    double maxH = Math.Max(cur.H, next.H);
                    double maxPt = Math.Max(Math.Max(cur.FontPt, next.FontPt), 4.0);
                    double gap = next.X - (cur.X + cur.W);
                    bool sameLine = Math.Abs(cy1 - cy2) <= maxH * 0.45;
                    bool sameSize = Math.Abs(cur.FontPt - next.FontPt) <= maxPt * 0.35 + 1.0;
                    // Allow negative overlap up to -0.90*pt for narrow glyphs when /W or /Widths uses DefaultWidth,
                    // and positive kerning/tracking up to 0.26*pt without inserting a false space.
                    bool noSpaceGap = gap >= -maxPt * 0.90 && gap <= maxPt * 0.26;

                    if (sameLine && sameSize && noSpaceGap)
                    {
                        double right = Math.Max(cur.X + cur.W, next.X + next.W);
                        double top = Math.Min(cur.Y, next.Y);
                        double bot = Math.Max(cur.Y + cur.H, next.Y + next.H);
                        cur.Text += next.Text;
                        cur.X = Math.Min(cur.X, next.X);
                        cur.Y = top;
                        cur.W = right - cur.X;
                        cur.H = bot - top;
                        cur.FontPt = Math.Max(cur.FontPt, next.FontPt);
                    }
                    else
                    {
                        merged.Add(cur);
                        cur = next;
                    }
                }
                merged.Add(cur);
                return merged;
            }

            private class PageEntry
            {
                public string PageDict;
                public string ResourcesDict;
                public double[] MediaBox;
                public double[] CropBox;
            }

            private void CollectPages(int nodeObj, string inheritedRes, double[] inheritedBox, List<PageEntry> list)
            {
                string dict = GetObjectText(nodeObj);
                if (dict == null) return;

                string res = ExtractInlineOrRefDict(dict, "/Resources") ?? inheritedRes;
                double[] mbox = GetNumberArray(dict, "/MediaBox") ?? inheritedBox;
                double[] cbox = GetNumberArray(dict, "/CropBox");

                string type = GetNameValue(dict, "/Type");
                List<int> kids = GetRefsArray(dict, "/Kids");
                if (type == "Pages" || kids.Count > 0)
                {
                    foreach (int k in kids)
                        CollectPages(k, res, mbox, list);
                }
                else
                {
                    list.Add(new PageEntry {
                        PageDict = dict,
                        ResourcesDict = res,
                        MediaBox = mbox,
                        CropBox = cbox
                    });
                }
            }

            private Dictionary<string, PdfFontInfo> LoadFonts(string resDict)
            {
                var map = new Dictionary<string, PdfFontInfo>();
                if (string.IsNullOrEmpty(resDict)) return map;
                string fontSub = ExtractInlineOrRefDict(resDict, "/Font");
                if (string.IsNullOrEmpty(fontSub)) return map;

                foreach (var kv in ParseDictRefs(fontSub))
                {
                    PdfFontInfo fi = ParseFont(kv.Value);
                    if (fi != null) map[kv.Key] = fi;
                }
                return map;
            }

            private Dictionary<string, int> LoadXObjects(string resDict)
            {
                var map = new Dictionary<string, int>();
                if (string.IsNullOrEmpty(resDict)) return map;
                string xobjSub = ExtractInlineOrRefDict(resDict, "/XObject");
                if (string.IsNullOrEmpty(xobjSub)) return map;
                foreach (var kv in ParseDictRefs(xobjSub)) map[kv.Key] = kv.Value;
                return map;
            }

            private PdfFontInfo ParseFont(int fontObj)
            {
                string dict = GetObjectText(fontObj);
                if (dict == null) return null;
                var fi = new PdfFontInfo();
                string subtype = GetNameValue(dict, "/Subtype");
                fi.IsType0 = (subtype == "Type0");

                // ToUnicode CMap
                int toUniRef = GetRefValue(dict, "/ToUnicode");
                if (toUniRef > 0)
                {
                    byte[] raw;
                    string udict = GetObjectBytes(toUniRef, out raw);
                    if (raw != null)
                    {
                        byte[] dec = DecodeStream(udict ?? "", raw);
                        if (dec != null) ParseToUnicodeCMap(Encoding.GetEncoding(28591).GetString(dec), fi.ToUnicode);
                    }
                }

                // Encoding
                int encRef = GetRefValue(dict, "/Encoding");
                string encText = encRef > 0 ? GetObjectText(encRef) : ExtractInlineDict(dict, "/Encoding");
                if (!string.IsNullOrEmpty(encText))
                {
                    if (encText.IndexOf("/MacRomanEncoding", StringComparison.Ordinal) >= 0) fi.BaseEncoding = "MacRoman";
                    ParseDifferences(encText, fi.Diffs);
                }
                else
                {
                    string encName = GetNameValue(dict, "/Encoding");
                    if (encName == "MacRomanEncoding") fi.BaseEncoding = "MacRoman";
                }

                // Widths for simple fonts
                fi.FirstChar = GetIntValue(dict, "/FirstChar", 0);
                fi.LastChar = GetIntValue(dict, "/LastChar", -1);
                double[] widths = GetNumberArrayOrRef(dict, "/Widths");
                if (widths != null)
                {
                    for (int i = 0; i < widths.Length; i++)
                    {
                        int code = fi.FirstChar + i;
                        if (code >= 0 && code < 256) fi.Widths[code] = widths[i];
                    }
                }

                // Type0 DescendantFonts widths
                if (fi.IsType0)
                {
                    var desc = GetRefsArray(dict, "/DescendantFonts");
                    if (desc.Count > 0)
                    {
                        string ddict = GetObjectText(desc[0]);
                        if (ddict != null)
                        {
                            fi.DefaultWidth = GetDoubleValue(ddict, "/DW", 1000);
                            ParseCidWidths(ddict, fi.CidWidths);
                        }
                    }
                }

                return fi;
            }

            private void InterpretContent(byte[] content, Dictionary<string, PdfFontInfo> fonts, Dictionary<string, int> xobjects,
                double bx0, double by0, double pageH, double[] initCtm, List<PdfTextWord> words, int depth)
            {
                if (depth > 4) return;
                var tokens = TokenizeContent(content);
                var ctmStack = new Stack<double[]>();
                double[] ctm = (double[])initCtm.Clone();
                double[] tm = new double[] { 1, 0, 0, 1, 0, 0 };
                double[] tlm = new double[] { 1, 0, 0, 1, 0, 0 };
                double tl = 0, tc = 0, tw = 0, tz = 100;
                double fontSize = 12;
                PdfFontInfo curFont = null;

                var operands = new List<ContentTok>();
                for (int i = 0; i < tokens.Count; i++)
                {
                    var tok = tokens[i];
                    if (tok.Kind != TokKind.Op)
                    {
                        operands.Add(tok);
                        continue;
                    }

                    string op = tok.Str;
                    if (op == "q") { ctmStack.Push((double[])ctm.Clone()); }
                    else if (op == "Q") { if (ctmStack.Count > 0) ctm = ctmStack.Pop(); }
                    else if (op == "cm" && operands.Count >= 6)
                    {
                        double[] m = new double[6];
                        for (int k = 0; k < 6; k++) m[k] = operands[operands.Count - 6 + k].Num;
                        ctm = MulMat(m, ctm);
                    }
                    else if (op == "BT")
                    {
                        tm = new double[] { 1, 0, 0, 1, 0, 0 };
                        tlm = new double[] { 1, 0, 0, 1, 0, 0 };
                    }
                    else if (op == "Tf" && operands.Count >= 2)
                    {
                        string fname = operands[operands.Count - 2].Str;
                        fontSize = operands[operands.Count - 1].Num;
                        fonts.TryGetValue(fname, out curFont);
                    }
                    else if (op == "TL" && operands.Count >= 1) { tl = operands[operands.Count - 1].Num; }
                    else if (op == "Tc" && operands.Count >= 1) { tc = operands[operands.Count - 1].Num; }
                    else if (op == "Tw" && operands.Count >= 1) { tw = operands[operands.Count - 1].Num; }
                    else if (op == "Tz" && operands.Count >= 1) { tz = operands[operands.Count - 1].Num; }
                    else if (op == "Tm" && operands.Count >= 6)
                    {
                        for (int k = 0; k < 6; k++) tm[k] = operands[operands.Count - 6 + k].Num;
                        tlm = (double[])tm.Clone();
                    }
                    else if (op == "Td" && operands.Count >= 2)
                    {
                        double tx = operands[operands.Count - 2].Num;
                        double ty = operands[operands.Count - 1].Num;
                        tlm = MulMat(new double[] { 1, 0, 0, 1, tx, ty }, tlm);
                        tm = (double[])tlm.Clone();
                    }
                    else if (op == "TD" && operands.Count >= 2)
                    {
                        double tx = operands[operands.Count - 2].Num;
                        double ty = operands[operands.Count - 1].Num;
                        tl = -ty;
                        tlm = MulMat(new double[] { 1, 0, 0, 1, tx, ty }, tlm);
                        tm = (double[])tlm.Clone();
                    }
                    else if (op == "T*")
                    {
                        tlm = MulMat(new double[] { 1, 0, 0, 1, 0, -tl }, tlm);
                        tm = (double[])tlm.Clone();
                    }
                    else if (op == "Tj" && operands.Count >= 1)
                    {
                        EmitTextRun(operands[operands.Count - 1].Bytes, curFont, fontSize, tc, tw, tz, tm, ctm, bx0, by0, pageH, words);
                    }
                    else if (op == "'" && operands.Count >= 1)
                    {
                        tlm = MulMat(new double[] { 1, 0, 0, 1, 0, -tl }, tlm);
                        tm = (double[])tlm.Clone();
                        EmitTextRun(operands[operands.Count - 1].Bytes, curFont, fontSize, tc, tw, tz, tm, ctm, bx0, by0, pageH, words);
                    }
                    else if (op == "\"" && operands.Count >= 3)
                    {
                        tw = operands[operands.Count - 3].Num;
                        tc = operands[operands.Count - 2].Num;
                        tlm = MulMat(new double[] { 1, 0, 0, 1, 0, -tl }, tlm);
                        tm = (double[])tlm.Clone();
                        EmitTextRun(operands[operands.Count - 1].Bytes, curFont, fontSize, tc, tw, tz, tm, ctm, bx0, by0, pageH, words);
                    }
                    else if (op == "TJ" && operands.Count >= 1 && operands[operands.Count - 1].Arr != null)
                    {
                        EmitTjRun(operands[operands.Count - 1].Arr, curFont, fontSize, tc, tw, tz, tm, ctm, bx0, by0, pageH, words);
                    }
                    else if (op == "Do" && operands.Count >= 1)
                    {
                        string xname = operands[operands.Count - 1].Str;
                        int xobj;
                        if (xobjects.TryGetValue(xname, out xobj))
                        {
                            byte[] raw;
                            string xdict = GetObjectBytes(xobj, out raw);
                            if (xdict != null && raw != null && GetNameValue(xdict, "/Subtype") == "Form")
                            {
                                byte[] dec = DecodeStream(xdict, raw);
                                if (dec != null)
                                {
                                    double[] mat = GetNumberArray(xdict, "/Matrix") ?? new double[] { 1, 0, 0, 1, 0, 0 };
                                    var subFonts = LoadFonts(ExtractInlineOrRefDict(xdict, "/Resources")) ?? fonts;
                                    if (subFonts.Count == 0) subFonts = fonts;
                                    var subXobj = LoadXObjects(ExtractInlineOrRefDict(xdict, "/Resources"));
                                    InterpretContent(dec, subFonts, subXobj, bx0, by0, pageH, MulMat(mat, ctm), words, depth + 1);
                                }
                            }
                        }
                    }

                    operands.Clear();
                }
            }

            private static void EmitTjRun(List<ContentTok> arr, PdfFontInfo font, double fontSize, double tc, double tw, double tz,
                double[] tm, double[] ctm, double bx0, double by0, double pageH, List<PdfTextWord> words)
            {
                if (arr == null || arr.Count == 0) return;
                bool isTwoByte = font != null && font.IsType0;
                int step = isTwoByte ? 2 : 1;

                double effScale = Math.Sqrt(tm[0] * tm[0] + tm[1] * tm[1]) * Math.Sqrt(ctm[0] * ctm[0] + ctm[1] * ctm[1]);
                if (effScale <= 0.01) effScale = 1.0;
                double pt = Math.Abs(fontSize) * effScale;
                if (pt <= 0.5) pt = 10;

                var curWord = new StringBuilder();
                double wordStartX = 0, wordStartY = 0, wordW = 0;
                bool inWord = false;

                foreach (var item in arr)
                {
                    if (item.Kind == TokKind.Num)
                    {
                        double dx = -item.Num / 1000.0 * fontSize * (tz / 100.0);
                        tm[4] += dx * tm[0];
                        tm[5] += dx * tm[1];
                        double visualShift = dx * (tz != 0 ? effScale : 1.0);
                        if (inWord && curWord.Length > 0 && visualShift >= pt * 0.25)
                        {
                            words.Add(new PdfTextWord { Text = curWord.ToString(), X = wordStartX, Y = wordStartY, W = Math.Max(2, wordW), H = pt * 1.15, FontPt = pt });
                            curWord.Clear();
                            inWord = false;
                        }
                    }
                    else if (item.Kind == TokKind.Bytes && item.Bytes != null)
                    {
                        byte[] raw = item.Bytes;
                        for (int i = 0; i < raw.Length; i += step)
                        {
                            int code = isTwoByte ? ((i + 1 < raw.Length) ? ((raw[i] << 8) | raw[i + 1]) : raw[i]) : raw[i];
                            string ch = DecodeChar(code, font);
                            double gw = GetGlyphWidth(code, font);
                            double adv = ((gw / 1000.0) * fontSize + tc + (code == 32 ? tw : 0)) * (tz / 100.0);

                            double[] p = ApplyMat(tm[4], tm[5], ctm);
                            double px = p[0] - bx0;
                            double py = pageH - (p[1] - by0) - pt * 0.85;
                            double cw = Math.Abs((gw / 1000.0) * pt * (tz / 100.0));

                            if (string.IsNullOrWhiteSpace(ch))
                            {
                                if (inWord && curWord.Length > 0)
                                {
                                    words.Add(new PdfTextWord { Text = curWord.ToString(), X = wordStartX, Y = wordStartY, W = Math.Max(2, wordW), H = pt * 1.15, FontPt = pt });
                                    curWord.Clear();
                                    inWord = false;
                                }
                            }
                            else
                            {
                                if (!inWord)
                                {
                                    inWord = true;
                                    wordStartX = px;
                                    wordStartY = py;
                                    wordW = 0;
                                }
                                curWord.Append(ch);
                                wordW = Math.Max(wordW, (px + cw) - wordStartX);
                            }

                            tm[4] += adv * tm[0];
                            tm[5] += adv * tm[1];
                        }
                    }
                }

                if (inWord && curWord.Length > 0)
                {
                    words.Add(new PdfTextWord { Text = curWord.ToString(), X = wordStartX, Y = wordStartY, W = Math.Max(2, wordW), H = pt * 1.15, FontPt = pt });
                }
            }

            private static void EmitTextRun(byte[] raw, PdfFontInfo font, double fontSize, double tc, double tw, double tz,
                double[] tm, double[] ctm, double bx0, double by0, double pageH, List<PdfTextWord> words)
            {
                if (raw == null || raw.Length == 0) return;
                bool isTwoByte = font != null && font.IsType0;
                int step = isTwoByte ? 2 : 1;

                double effScale = Math.Sqrt(tm[0] * tm[0] + tm[1] * tm[1]) * Math.Sqrt(ctm[0] * ctm[0] + ctm[1] * ctm[1]);
                if (effScale <= 0.01) effScale = 1.0;
                double pt = Math.Abs(fontSize) * effScale;
                if (pt <= 0.5) pt = 10;

                var curWord = new StringBuilder();
                double wordStartX = 0, wordStartY = 0, wordW = 0;
                bool inWord = false;

                for (int i = 0; i < raw.Length; i += step)
                {
                    int code = isTwoByte ? ((i + 1 < raw.Length) ? ((raw[i] << 8) | raw[i + 1]) : raw[i]) : raw[i];
                    string ch = DecodeChar(code, font);
                    double gw = GetGlyphWidth(code, font);
                    double adv = ((gw / 1000.0) * fontSize + tc + (code == 32 ? tw : 0)) * (tz / 100.0);

                    double[] p = ApplyMat(tm[4], tm[5], ctm);
                    double px = p[0] - bx0;
                    double py = pageH - (p[1] - by0) - pt * 0.85;
                    double cw = Math.Abs((gw / 1000.0) * pt * (tz / 100.0));

                    if (string.IsNullOrWhiteSpace(ch))
                    {
                        if (inWord && curWord.Length > 0)
                        {
                            words.Add(new PdfTextWord { Text = curWord.ToString(), X = wordStartX, Y = wordStartY, W = Math.Max(2, wordW), H = pt * 1.15, FontPt = pt });
                            curWord.Clear();
                            inWord = false;
                        }
                    }
                    else
                    {
                        if (!inWord)
                        {
                            inWord = true;
                            wordStartX = px;
                            wordStartY = py;
                            wordW = 0;
                        }
                        curWord.Append(ch);
                        wordW = Math.Max(wordW, (px + cw) - wordStartX);
                    }

                    tm[4] += adv * tm[0];
                    tm[5] += adv * tm[1];
                }

                if (inWord && curWord.Length > 0)
                {
                    words.Add(new PdfTextWord { Text = curWord.ToString(), X = wordStartX, Y = wordStartY, W = Math.Max(2, wordW), H = pt * 1.15, FontPt = pt });
                }
            }

            private static double GetGlyphWidth(int code, PdfFontInfo font)
            {
                if (font == null) return 500;
                if (font.IsType0)
                {
                    double w;
                    if (font.CidWidths.TryGetValue(code, out w)) return w;
                    return font.DefaultWidth;
                }
                if (code >= 0 && code < 256) return font.Widths[code];
                return 500;
            }

            private static string DecodeChar(int code, PdfFontInfo font)
            {
                if (font != null)
                {
                    string u;
                    if (font.ToUnicode.TryGetValue(code, out u)) return u;
                    if (!font.IsType0 && font.Diffs.TryGetValue(code, out u)) return u;
                }
                if (code >= 32 && code <= 126) return ((char)code).ToString();
                if (code >= 128 && code <= 255)
                {
                    int cp = (font != null && font.BaseEncoding == "MacRoman") ? 10000 : 1252;
                    return Encoding.GetEncoding(cp).GetString(new byte[] { (byte)code });
                }
                return "";
            }

            private static void GroupWordsIntoLines(List<PdfTextWord> words, List<PdfTextLine> lines)
            {
                var used = new bool[words.Count];
                for (int i = 0; i < words.Count; i++)
                {
                    if (used[i]) continue;
                    var cur = words[i]; used[i] = true;
                    var line = new PdfTextLine { Text = cur.Text, X = cur.X, Y = cur.Y, W = cur.W, H = cur.H, FontPt = cur.FontPt };
                    bool extended = true;
                    while (extended)
                    {
                        extended = false;
                        int best = -1; double bestGap = double.MaxValue;
                        for (int j = 0; j < words.Count; j++)
                        {
                            if (used[j]) continue;
                            var o = words[j];
                            double cy1 = line.Y + line.H / 2, cy2 = o.Y + o.H / 2;
                            if (Math.Abs(cy1 - cy2) > Math.Max(line.H, o.H) * 0.5) continue;
                            double gap = o.X - (line.X + line.W);
                            if (gap < -2 || gap > Math.Max(line.FontPt, 6) * 1.2) continue;
                            if (gap < bestGap) { bestGap = gap; best = j; }
                        }
                        if (best >= 0)
                        {
                            var o = words[best]; used[best] = true;
                            line.Text += (bestGap > 1 ? " " : "") + o.Text;
                            double top = Math.Min(line.Y, o.Y), bot = Math.Max(line.Y + line.H, o.Y + o.H);
                            line.W = (o.X + o.W) - line.X; line.Y = top; line.H = bot - top;
                            extended = true;
                        }
                    }
                    lines.Add(line);
                }
            }

            // --- CMap & Font Helpers ---
            private static void ParseToUnicodeCMap(string cmap, Dictionary<int, string> map)
            {
                int idx = 0;
                while (idx < cmap.Length)
                {
                    int bfchar = cmap.IndexOf("beginbfchar", idx, StringComparison.Ordinal);
                    int bfrange = cmap.IndexOf("beginbfrange", idx, StringComparison.Ordinal);
                    if (bfchar < 0 && bfrange < 0) break;
                    if (bfchar >= 0 && (bfrange < 0 || bfchar < bfrange))
                    {
                        int end = cmap.IndexOf("endbfchar", bfchar, StringComparison.Ordinal);
                        if (end < 0) break;
                        string block = cmap.Substring(bfchar + 11, end - (bfchar + 11));
                        var hexs = ExtractHexTokens(block);
                        for (int i = 0; i + 1 < hexs.Count; i += 2)
                        {
                            int src = ParseHexInt(hexs[i]);
                            map[src] = DecodeUtf16Hex(hexs[i + 1]);
                        }
                        idx = end + 9;
                    }
                    else
                    {
                        int end = cmap.IndexOf("endbfrange", bfrange, StringComparison.Ordinal);
                        if (end < 0) break;
                        string block = cmap.Substring(bfrange + 12, end - (bfrange + 12));
                        ParseBfRangeBlock(block, map);
                        idx = end + 10;
                    }
                }
            }

            private static void ParseBfRangeBlock(string block, Dictionary<int, string> map)
            {
                int p = 0;
                while (p < block.Length)
                {
                    while (p < block.Length && block[p] != '<') p++;
                    if (p >= block.Length) break;
                    string s1 = ReadHex(block, ref p);
                    while (p < block.Length && block[p] != '<') p++;
                    if (p >= block.Length) break;
                    string s2 = ReadHex(block, ref p);
                    int c1 = ParseHexInt(s1), c2 = ParseHexInt(s2);
                    while (p < block.Length && char.IsWhiteSpace(block[p])) p++;
                    if (p >= block.Length) break;
                    if (block[p] == '[')
                    {
                        p++;
                        int code = c1;
                        while (p < block.Length && block[p] != ']')
                        {
                            if (block[p] == '<')
                            {
                                string dst = ReadHex(block, ref p);
                                if (code <= c2) map[code++] = DecodeUtf16Hex(dst);
                            }
                            else p++;
                        }
                        if (p < block.Length) p++;
                    }
                    else if (block[p] == '<')
                    {
                        string dstHex = ReadHex(block, ref p);
                        if (dstHex.Length > 4)
                        {
                            // Surrogate pair / multi-code-unit UTF-16BE (e.g. emoji)
                            string baseStr = DecodeUtf16Hex(dstHex);
                            int cp = (baseStr.Length > 0 && char.IsHighSurrogate(baseStr, 0))
                                ? char.ConvertToUtf32(baseStr, 0)
                                : ParseHexInt(dstHex);
                            for (int c = c1; c <= c2 && (c - c1) < 2048; c++)
                            {
                                string s = SafeFromUtf32(cp + (c - c1));
                                if (s.Length > 0) map[c] = s;
                            }
                        }
                        else
                        {
                            int baseVal = ParseHexInt(dstHex);
                            for (int c = c1; c <= c2 && (c - c1) < 2048; c++)
                            {
                                string s = SafeFromUtf32(baseVal + (c - c1));
                                if (s.Length > 0) map[c] = s;
                            }
                        }
                    }
                    else
                    {
                        p++;
                    }
                }
            }

            private static string SafeFromUtf32(int codePoint)
            {
                if (codePoint < 0 || codePoint > 0x10FFFF) return "";
                if (codePoint >= 0xD800 && codePoint <= 0xDFFF) return "";
                try { return char.ConvertFromUtf32(codePoint); }
                catch { return ""; }
            }

            private static List<string> ExtractHexTokens(string s)
            {
                var list = new List<string>();
                int p = 0;
                while (p < s.Length)
                {
                    if (s[p] == '<') list.Add(ReadHex(s, ref p));
                    else p++;
                }
                return list;
            }

            private static string ReadHex(string s, ref int p)
            {
                p++;
                int start = p;
                while (p < s.Length && s[p] != '>') p++;
                string res = s.Substring(start, p - start).Trim();
                if (p < s.Length) p++;
                return res;
            }

            private static int ParseHexInt(string h)
            {
                int v = 0;
                int.TryParse(h, NumberStyles.HexNumber, CultureInfo.InvariantCulture, out v);
                return v;
            }

            private static string DecodeUtf16Hex(string h)
            {
                if (h.Length % 2 == 1) h = "0" + h;
                if (h.Length == 2) return ((char)ParseHexInt(h)).ToString();
                byte[] b = new byte[h.Length / 2];
                for (int i = 0; i < b.Length; i++)
                {
                    b[i] = byte.Parse(h.Substring(i * 2, 2), NumberStyles.HexNumber, CultureInfo.InvariantCulture);
                }
                return Encoding.BigEndianUnicode.GetString(b);
            }

            private static void ParseDifferences(string encText, Dictionary<int, string> diffs)
            {
                int idx = encText.IndexOf("/Differences", StringComparison.Ordinal);
                if (idx < 0) return;
                int lb = encText.IndexOf('[', idx);
                int rb = lb >= 0 ? encText.IndexOf(']', lb) : -1;
                if (lb < 0 || rb < 0) return;
                string inner = encText.Substring(lb + 1, rb - lb - 1);
                string[] parts = inner.Split(new[] { ' ', '\t', '\r', '\n' }, StringSplitOptions.RemoveEmptyEntries);
                int code = 0;
                foreach (string pt in parts)
                {
                    int n;
                    if (int.TryParse(pt, out n)) { code = n; }
                    else if (pt.StartsWith("/"))
                    {
                        string mapped = GlyphNameToChar(pt.Substring(1));
                        if (mapped != null) diffs[code] = mapped;
                        code++;
                    }
                }
            }

            private static string GlyphNameToChar(string name)
            {
                if (name == "space") return " ";
                if (name == "scaron") return "š"; if (name == "Scaron") return "Š";
                if (name == "ccaron") return "č"; if (name == "Ccaron") return "Č";
                if (name == "rcaron") return "ř"; if (name == "Rcaron") return "Ř";
                if (name == "zcaron") return "ž"; if (name == "Zcaron") return "Ž";
                if (name == "ecaron") return "ě"; if (name == "Ecaron") return "Ě";
                if (name == "uring") return "ů"; if (name == "Uring") return "Ů";
                if (name == "yacute") return "ý"; if (name == "Yacute") return "Ý";
                if (name == "aacute") return "á"; if (name == "Aacute") return "Á";
                if (name == "eacute") return "é"; if (name == "Eacute") return "É";
                if (name == "iacute") return "í"; if (name == "Iacute") return "Í";
                if (name == "oacute") return "ó"; if (name == "Oacute") return "Ó";
                if (name == "uacute") return "ú"; if (name == "Uacute") return "Ú";
                if (name == "dcaron") return "ď"; if (name == "Dcaron") return "Ď";
                if (name == "tcaron") return "ť"; if (name == "Tcaron") return "Ť";
                if (name == "ncaron") return "ň"; if (name == "Ncaron") return "Ň";
                if (name == "endash") return "–"; if (name == "emdash") return "—";
                if (name == "Euro") return "€"; if (name == "perthousand") return "‰";
                if (name == "quotedblbase") return "„"; if (name == "quotedblleft") return "“";
                if (name == "quotedblright") return "”"; if (name == "quotesinglbase") return "‚";
                if (name == "guilsinglleft") return "‹"; if (name == "guilsinglright") return "›";
                if (name == "section") return "§"; if (name == "degree") return "°";
                if (name == "bullet") return "•"; if (name == "copyright") return "©";
                if (name == "registered") return "®"; if (name == "trademark") return "™";
                if (name == "nonbreakingspace" || name == "nbspace") return " ";
                if (name.StartsWith("uni") && name.Length >= 7)
                {
                    int u;
                    if (int.TryParse(name.Substring(3, 4), NumberStyles.HexNumber, CultureInfo.InvariantCulture, out u))
                        return SafeFromUtf32(u);
                }
                if (name.StartsWith("u") && name.Length >= 5 && name.Length <= 7)
                {
                    int u;
                    if (int.TryParse(name.Substring(1), NumberStyles.HexNumber, CultureInfo.InvariantCulture, out u))
                        return SafeFromUtf32(u);
                }
                return null;
            }

            private void ParseCidWidths(string ddict, Dictionary<int, double> map)
            {
                int idx = -1;
                int searchFrom = 0;
                while (searchFrom < ddict.Length)
                {
                    int pos = ddict.IndexOf("/W", searchFrom, StringComparison.Ordinal);
                    if (pos < 0) break;
                    int after = pos + 2;
                    if (after >= ddict.Length || IsDelimOrWhite((byte)ddict[after]))
                    {
                        idx = pos;
                        break;
                    }
                    searchFrom = after;
                }
                if (idx < 0) return;

                string wSource = ddict;
                int pStart = idx + 2;
                while (pStart < ddict.Length && char.IsWhiteSpace(ddict[pStart])) pStart++;
                if (pStart < ddict.Length && char.IsDigit(ddict[pStart]))
                {
                    int refNum = GetRefValue(ddict.Substring(idx), "/W");
                    if (refNum > 0)
                    {
                        string refText = GetObjectText(refNum);
                        if (!string.IsNullOrEmpty(refText)) { wSource = refText; pStart = 0; }
                    }
                }

                int lb = wSource.IndexOf('[', pStart);
                if (lb < 0) return;
                int p = lb + 1, depth = 1;
                while (p < wSource.Length && depth > 0)
                {
                    if (wSource[p] == '[') depth++;
                    else if (wSource[p] == ']') depth--;
                    p++;
                }
                string inner = wSource.Substring(lb + 1, Math.Max(0, p - lb - 2));
                var toks = inner.Replace("[", " [ ").Replace("]", " ] ").Split(new[] { ' ', '\t', '\r', '\n' }, StringSplitOptions.RemoveEmptyEntries);
                int i = 0;
                while (i < toks.Length)
                {
                    int c1;
                    if (!int.TryParse(toks[i++], out c1)) continue;
                    if (i < toks.Length && toks[i] == "[")
                    {
                        i++;
                        int cid = c1;
                        while (i < toks.Length && toks[i] != "]")
                        {
                            double w;
                            if (double.TryParse(toks[i++], NumberStyles.Any, CultureInfo.InvariantCulture, out w))
                                map[cid++] = w;
                        }
                        if (i < toks.Length) i++;
                    }
                    else if (i + 1 < toks.Length)
                    {
                        int c2; double w;
                        if (int.TryParse(toks[i++], out c2) && double.TryParse(toks[i++], NumberStyles.Any, CultureInfo.InvariantCulture, out w))
                        {
                            for (int c = c1; c <= c2 && (c - c1) < 2048; c++) map[c] = w;
                        }
                    }
                }
            }

            // --- Content Tokenizer ---
            private enum TokKind { Num, Str, Bytes, Arr, Op }
            private class ContentTok
            {
                public TokKind Kind;
                public double Num;
                public string Str;
                public byte[] Bytes;
                public List<ContentTok> Arr;
            }

            private static List<ContentTok> TokenizeContent(byte[] buf)
            {
                var list = new List<ContentTok>();
                var stack = new Stack<List<ContentTok>>();
                var curList = list;
                int p = 0, len = buf.Length;

                while (p < len)
                {
                    byte b = buf[p];
                    if (IsWhite(b) || b == '\r' || b == '\n') { p++; continue; }
                    if (b == '%') { while (p < len && buf[p] != '\n' && buf[p] != '\r') p++; continue; }

                    if (b == '(')
                    {
                        p++;
                        var ms = new MemoryStream();
                        int par = 1;
                        while (p < len && par > 0)
                        {
                            byte c = buf[p++];
                            if (c == '\\' && p < len)
                            {
                                byte n = buf[p++];
                                if (n == 'n') ms.WriteByte((byte)'\n');
                                else if (n == 'r') ms.WriteByte((byte)'\r');
                                else if (n == 't') ms.WriteByte((byte)'\t');
                                else if (n >= '0' && n <= '7')
                                {
                                    int oct = n - '0';
                                    for (int k = 0; k < 2 && p < len && buf[p] >= '0' && buf[p] <= '7'; k++)
                                        oct = oct * 8 + (buf[p++] - '0');
                                    ms.WriteByte((byte)oct);
                                }
                                else ms.WriteByte(n);
                            }
                            else if (c == '(') { par++; ms.WriteByte(c); }
                            else if (c == ')') { par--; if (par > 0) ms.WriteByte(c); }
                            else ms.WriteByte(c);
                        }
                        curList.Add(new ContentTok { Kind = TokKind.Bytes, Bytes = ms.ToArray() });
                    }
                    else if (b == '<')
                    {
                        if (p + 1 < len && buf[p + 1] == '<') { p += 2; continue; }
                        p++;
                        var ms = new MemoryStream();
                        int hi = -1;
                        while (p < len && buf[p] != '>')
                        {
                            int v = HexVal(buf[p++]);
                            if (v >= 0)
                            {
                                if (hi < 0) hi = v;
                                else { ms.WriteByte((byte)((hi << 4) | v)); hi = -1; }
                            }
                        }
                        if (hi >= 0) ms.WriteByte((byte)(hi << 4));
                        if (p < len) p++;
                        curList.Add(new ContentTok { Kind = TokKind.Bytes, Bytes = ms.ToArray() });
                    }
                    else if (b == '>')
                    {
                        if (p + 1 < len && buf[p + 1] == '>') p += 2;
                        else p++;
                        continue;
                    }
                    else if (b == '{' || b == '}' || b == ')')
                    {
                        p++;
                        continue;
                    }
                    else if (b == '[')
                    {
                        p++;
                        var arr = new List<ContentTok>();
                        stack.Push(curList);
                        curList = arr;
                    }
                    else if (b == ']')
                    {
                        p++;
                        if (stack.Count > 0)
                        {
                            var finished = curList;
                            curList = stack.Pop();
                            curList.Add(new ContentTok { Kind = TokKind.Arr, Arr = finished });
                        }
                    }
                    else if (b == '/')
                    {
                        p++;
                        int st = p;
                        while (p < len && !IsDelimOrWhite(buf[p])) p++;
                        curList.Add(new ContentTok { Kind = TokKind.Str, Str = Encoding.ASCII.GetString(buf, st, p - st) });
                    }
                    else
                    {
                        int st = p;
                        while (p < len && !IsDelimOrWhite(buf[p])) p++;
                        if (p == st) { p++; continue; }
                        string s = Encoding.ASCII.GetString(buf, st, p - st);
                        double num;
                        if (double.TryParse(s, NumberStyles.Any, CultureInfo.InvariantCulture, out num))
                            curList.Add(new ContentTok { Kind = TokKind.Num, Num = num });
                        else
                            curList.Add(new ContentTok { Kind = TokKind.Op, Str = s });
                    }
                }
                return list;
            }

            // --- Stream Decoding ---
            private static byte[] DecodeStream(string dict, byte[] raw)
            {
                if (raw == null || raw.Length == 0) return raw;
                if (dict.IndexOf("/FlateDecode", StringComparison.Ordinal) < 0) return raw;
                try
                {
                    int offset = (raw.Length >= 2 && (raw[0] & 0x0F) == 8) ? 2 : 0;
                    using (var input = new MemoryStream(raw, offset, raw.Length - offset))
                    using (var ds = new DeflateStream(input, CompressionMode.Decompress))
                    using (var outMs = new MemoryStream())
                    {
                        ds.CopyTo(outMs);
                        byte[] dec = outMs.ToArray();
                        int predictor = GetIntValue(dict, "/Predictor", 1);
                        int cols = GetIntValue(dict, "/Columns", 1);
                        if (predictor >= 10 && cols > 0) return UnpredictPng(dec, cols);
                        return dec;
                    }
                }
                catch { return raw; }
            }

            private static byte[] UnpredictPng(byte[] data, int cols)
            {
                int rowBytes = cols + 1;
                if (rowBytes <= 1 || data.Length < rowBytes) return data;
                int rows = data.Length / rowBytes;
                byte[] outBuf = new byte[rows * cols];
                for (int r = 0; r < rows; r++)
                {
                    int filter = data[r * rowBytes];
                    int inOff = r * rowBytes + 1;
                    int outOff = r * cols;
                    for (int c = 0; c < cols; c++)
                    {
                        int x = data[inOff + c];
                        int a = c > 0 ? outBuf[outOff + c - 1] : 0;
                        int b = r > 0 ? outBuf[outOff - cols + c] : 0;
                        int cc = (r > 0 && c > 0) ? outBuf[outOff - cols + c - 1] : 0;
                        int val = x;
                        if (filter == 1) val = (x + a) & 0xFF;
                        else if (filter == 2) val = (x + b) & 0xFF;
                        else if (filter == 3) val = (x + ((a + b) >> 1)) & 0xFF;
                        else if (filter == 4)
                        {
                            int p = a + b - cc;
                            int pa = Math.Abs(p - a), pb = Math.Abs(p - b), pc = Math.Abs(p - cc);
                            int pr = (pa <= pb && pa <= pc) ? a : (pb <= pc ? b : cc);
                            val = (x + pr) & 0xFF;
                        }
                        outBuf[outOff + c] = (byte)val;
                    }
                }
                return outBuf;
            }

            // --- Matrix & Dict Helpers ---
            private static double[] MulMat(double[] a, double[] b)
            {
                return new double[] {
                    a[0]*b[0] + a[1]*b[2],
                    a[0]*b[1] + a[1]*b[3],
                    a[2]*b[0] + a[3]*b[2],
                    a[2]*b[1] + a[3]*b[3],
                    a[4]*b[0] + a[5]*b[2] + b[4],
                    a[4]*b[1] + a[5]*b[3] + b[5]
                };
            }

            private static double[] ApplyMat(double x, double y, double[] m)
            {
                return new double[] { x * m[0] + y * m[2] + m[4], x * m[1] + y * m[3] + m[5] };
            }

            private int FindRootObject()
            {
                int tailStart = Math.Max(0, data.Length - 2048);
                string tail = Encoding.ASCII.GetString(data, tailStart, data.Length - tailStart);
                int r = GetRefValue(tail, "/Root");
                if (r > 0) return r;
                foreach (var kv in objOffsets)
                {
                    string t = GetObjectText(kv.Key);
                    if (t != null && GetNameValue(t, "/Type") == "Catalog") return kv.Key;
                }
                return -1;
            }

            private string ExtractInlineOrRefDict(string dict, string key)
            {
                int r = GetRefValue(dict, key);
                if (r > 0) return GetObjectText(r);
                return ExtractInlineDict(dict, key);
            }

            private static string ExtractInlineDict(string dict, string key)
            {
                int idx = dict.IndexOf(key, StringComparison.Ordinal);
                if (idx < 0) return null;
                int p = idx + key.Length;
                while (p < dict.Length && char.IsWhiteSpace(dict[p])) p++;
                if (p + 1 >= dict.Length || dict[p] != '<' || dict[p + 1] != '<') return null;
                int start = p, depth = 0;
                while (p < dict.Length)
                {
                    if (dict[p] == '<' && p + 1 < dict.Length && dict[p + 1] == '<') { depth++; p += 2; }
                    else if (dict[p] == '>' && p + 1 < dict.Length && dict[p + 1] == '>')
                    {
                        depth--; p += 2;
                        if (depth <= 0) return dict.Substring(start, p - start);
                    }
                    else p++;
                }
                return null;
            }

            private static Dictionary<string, int> ParseDictRefs(string dict)
            {
                var map = new Dictionary<string, int>();
                int p = 0;
                while (p < dict.Length)
                {
                    if (dict[p] == '/')
                    {
                        p++;
                        int ns = p;
                        while (p < dict.Length && !char.IsWhiteSpace(dict[p]) && dict[p] != '<' && dict[p] != '[' && dict[p] != '/') p++;
                        string name = dict.Substring(ns, p - ns);
                        while (p < dict.Length && char.IsWhiteSpace(dict[p])) p++;
                        int r = TryParseRefAt(dict, p);
                        if (r > 0) map[name] = r;
                    }
                    else p++;
                }
                return map;
            }

            private static int GetRefValue(string dict, string key)
            {
                int idx = dict.IndexOf(key, StringComparison.Ordinal);
                if (idx < 0) return -1;
                int p = idx + key.Length;
                while (p < dict.Length && char.IsWhiteSpace(dict[p])) p++;
                return TryParseRefAt(dict, p);
            }

            private static int TryParseRefAt(string s, int p)
            {
                int n = 0;
                if (p >= s.Length || !char.IsDigit(s[p])) return -1;
                while (p < s.Length && char.IsDigit(s[p])) { n = n * 10 + (s[p] - '0'); p++; }
                if (p >= s.Length || !char.IsWhiteSpace(s[p])) return -1;
                while (p < s.Length && char.IsWhiteSpace(s[p])) p++;
                if (p >= s.Length || !char.IsDigit(s[p])) return -1;
                while (p < s.Length && char.IsDigit(s[p])) p++;
                if (p >= s.Length || !char.IsWhiteSpace(s[p])) return -1;
                while (p < s.Length && char.IsWhiteSpace(s[p])) p++;
                if (p < s.Length && s[p] == 'R') return n;
                return -1;
            }

            private static List<int> GetRefsArray(string dict, string key)
            {
                var list = new List<int>();
                int idx = dict.IndexOf(key, StringComparison.Ordinal);
                if (idx < 0) return list;
                int lb = dict.IndexOf('[', idx);
                int rb = lb >= 0 ? dict.IndexOf(']', lb) : -1;
                if (lb < 0 || rb < 0) return list;
                string inner = dict.Substring(lb + 1, rb - lb - 1);
                string[] parts = inner.Split(new[] { ' ', '\t', '\r', '\n' }, StringSplitOptions.RemoveEmptyEntries);
                for (int i = 0; i + 2 < parts.Length; i++)
                {
                    int n;
                    if (parts[i + 2] == "R" && int.TryParse(parts[i], out n)) { list.Add(n); i += 2; }
                }
                return list;
            }

            private static List<int> GetRefsArrayOrSingle(string dict, string key)
            {
                int s = GetRefValue(dict, key);
                if (s > 0) return new List<int> { s };
                return GetRefsArray(dict, key);
            }

            private static string GetNameValue(string dict, string key)
            {
                int idx = dict.IndexOf(key, StringComparison.Ordinal);
                if (idx < 0) return "";
                int p = idx + key.Length;
                while (p < dict.Length && char.IsWhiteSpace(dict[p])) p++;
                if (p >= dict.Length || dict[p] != '/') return "";
                p++;
                int st = p;
                while (p < dict.Length && !char.IsWhiteSpace(dict[p]) && dict[p] != '/' && dict[p] != '>' && dict[p] != ']') p++;
                return dict.Substring(st, p - st);
            }

            private static int GetIntValue(string dict, string key, int def)
            {
                int idx = dict.IndexOf(key, StringComparison.Ordinal);
                if (idx < 0) return def;
                int p = idx + key.Length;
                while (p < dict.Length && char.IsWhiteSpace(dict[p])) p++;
                int st = p;
                if (p < dict.Length && (dict[p] == '-' || dict[p] == '+')) p++;
                while (p < dict.Length && char.IsDigit(dict[p])) p++;
                int v;
                return int.TryParse(dict.Substring(st, p - st), out v) ? v : def;
            }

            private static double GetDoubleValue(string dict, string key, double def)
            {
                int idx = dict.IndexOf(key, StringComparison.Ordinal);
                if (idx < 0) return def;
                int p = idx + key.Length;
                while (p < dict.Length && char.IsWhiteSpace(dict[p])) p++;
                int st = p;
                while (p < dict.Length && (char.IsDigit(dict[p]) || dict[p] == '.' || dict[p] == '-')) p++;
                double v;
                return double.TryParse(dict.Substring(st, p - st), NumberStyles.Any, CultureInfo.InvariantCulture, out v) ? v : def;
            }

            private double[] GetNumberArrayOrRef(string dict, string key)
            {
                int r = GetRefValue(dict, key);
                if (r > 0)
                {
                    string t = GetObjectText(r);
                    if (t != null) return ParseArrayNumbers(t);
                }
                return GetNumberArray(dict, key);
            }

            private static double[] GetNumberArray(string dict, string key)
            {
                int idx = dict.IndexOf(key, StringComparison.Ordinal);
                if (idx < 0) return null;
                int lb = dict.IndexOf('[', idx);
                int rb = lb >= 0 ? dict.IndexOf(']', lb) : -1;
                if (lb < 0 || rb < 0) return null;
                return ParseArrayNumbers(dict.Substring(lb, rb - lb + 1));
            }

            private static double[] ParseArrayNumbers(string s)
            {
                int lb = s.IndexOf('['), rb = s.IndexOf(']');
                if (lb < 0 || rb <= lb) return null;
                string[] parts = s.Substring(lb + 1, rb - lb - 1).Split(new[] { ' ', '\t', '\r', '\n' }, StringSplitOptions.RemoveEmptyEntries);
                var list = new List<double>();
                foreach (string pt in parts)
                {
                    double v;
                    if (double.TryParse(pt, NumberStyles.Any, CultureInfo.InvariantCulture, out v)) list.Add(v);
                }
                return list.ToArray();
            }

            private string ReadAscii(int pos, int count)
            {
                if (pos < 0 || pos >= data.Length) return "";
                return Encoding.ASCII.GetString(data, pos, Math.Min(count, data.Length - pos));
            }

            private bool MatchWord(int pos, string w)
            {
                if (pos + w.Length > data.Length) return false;
                for (int i = 0; i < w.Length; i++) if (data[pos + i] != (byte)w[i]) return false;
                return pos + w.Length == data.Length || IsDelimOrWhite(data[pos + w.Length]);
            }

            private static int FindBytes(byte[] hay, int start, byte[] needle)
            {
                for (int i = start; i <= hay.Length - needle.Length; i++)
                {
                    bool ok = true;
                    for (int j = 0; j < needle.Length; j++) { if (hay[i + j] != needle[j]) { ok = false; break; } }
                    if (ok) return i;
                }
                return -1;
            }

            private static bool IsDigit(byte b) { return b >= '0' && b <= '9'; }
            private static bool IsWhite(byte b) { return b == ' ' || b == '\t' || b == '\r' || b == '\n' || b == 0 || b == 12; }
            private static bool IsDelimOrWhite(byte b) { return IsWhite(b) || b == '(' || b == ')' || b == '<' || b == '>' || b == '[' || b == ']' || b == '{' || b == '}' || b == '/' || b == '%'; }
            private static int HexVal(byte b)
            {
                if (b >= '0' && b <= '9') return b - '0';
                if (b >= 'a' && b <= 'f') return b - 'a' + 10;
                if (b >= 'A' && b <= 'F') return b - 'A' + 10;
                return -1;
            }
        }
    }
}
