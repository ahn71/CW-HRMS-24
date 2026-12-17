# Company-wise documentation generator

1. `npm install docx exceljs` (this folder)
2. For a new company, copy `pkg_data.js` (or `sbr_data.js`) to `<code>_data.js` and fill it from that company's DB, including the `meta` object (title, profile, comparison, attendance table, sources, next steps).
3. Build:
   - `node build_xlsx.js "<out>.xlsx" ./<code>_data.js`
   - `node build_docx.js "<out>.docx" ./<code>_data.js`
   (If you leave out the data path, `./pkg_data.js` is used.)
4. Open the .docx in Word, update the table of contents (right-click > Update Field), then Save As PDF.

Output is in Bangla: the builders have Bangla headings/columns, and `bn.js` translates data text through a glossary. Code identifiers (tables, columns, methods, files, URLs, IDs, quoted messages) are protected and stay in English. To fix a wrong translation, edit the glossary `G` in `bn.js`.

Data files: `pkg_data.js` (Paikarighor), `sbr_data.js` (Sayeman Beach Resort), `mf_data.js` (Mollah Fashion).
Never put passwords, keys or connection strings in a data file.

Each company document is self-contained: it must not name any other company. After building, run `node leak.js` (needs the outputs in place); every line must say `0 hits`.
