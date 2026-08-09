/*
 * docscan OCR glue — 以 Tesseract.js 在「使用者裝置本機」執行的免費 OCR。
 *
 * 憲章決策 D4：裝置端優先、OCR 不外傳。Tesseract.js 為純瀏覽器端 WASM，
 * recognize() 全程在本機執行，**影像不會上傳任何伺服器**。
 *
 * ★ 資產全部「自我託管」於同源（web/tesseract、web/tessdata）——不依賴任何第三方 CDN：
 *   - 首次載入從自家網站下載函式庫＋語言模型（chi_tra + eng，best_int 精簡模型），
 *     之後由瀏覽器 / Service Worker 快取，離線也能辨識。
 *   - 對 Dart 只暴露一個全域函式：window.docscanOcr(dataUrl, onProgress) → Promise<{text, confidence}>
 */
(function () {
  'use strict';

  // 以文件 base href 解析同源絕對路徑（本機為 "/"，GitHub Pages 為 "/ai-document-center/"）。
  var TESS_DIR = new URL('tesseract/', document.baseURI).href;
  var LANG_DIR = new URL('tessdata/', document.baseURI).href;
  var LIB_URL = TESS_DIR + 'tesseract.min.js';
  var WORKER_URL = TESS_DIR + 'worker.min.js';

  var _libLoading = null;
  var _worker = null;
  var _workerReady = null;
  var _currentOnProgress = null;

  function loadLibrary() {
    if (window.Tesseract) return Promise.resolve();
    if (_libLoading) return _libLoading;
    _libLoading = new Promise(function (resolve, reject) {
      var s = document.createElement('script');
      s.src = LIB_URL;
      s.async = true;
      s.onload = function () { resolve(); };
      s.onerror = function () {
        _libLoading = null;
        reject(new Error('無法載入 OCR 函式庫，請重新整理後再試。'));
      };
      document.head.appendChild(s);
    });
    return _libLoading;
  }

  function ensureWorker() {
    if (_worker) return _workerReady;
    _workerReady = loadLibrary().then(function () {
      return window.Tesseract.createWorker(['chi_tra', 'eng'], 1, {
        workerPath: WORKER_URL,
        corePath: TESS_DIR, // 目錄：worker 依 SIMD 支援自動選擇 lstm 核心
        langPath: LANG_DIR, // 內含未壓縮 chi_tra.traineddata / eng.traineddata
        gzip: false, // 自我託管未壓縮模型，避免各主機 Content-Encoding 重複解壓問題
        logger: function (m) {
          if (!_currentOnProgress) return;
          try {
            var p = (typeof m.progress === 'number') ? m.progress : -1;
            _currentOnProgress(m.status || '', p);
          } catch (e) { /* 忽略回呼錯誤 */ }
        },
      });
    }).then(function (worker) {
      _worker = worker;
      return worker;
    }).catch(function (err) {
      _workerReady = null; // 允許重試
      throw err;
    });
    return _workerReady;
  }

  /**
   * 辨識影像文字（本機執行、圖片不上傳）。
   * @param {string} dataUrl 影像 data URL。
   * @param {function(string, number)=} onProgress (status, progress 0..1，未知為 -1)。
   * @returns {Promise<{text:string, confidence:number}>}
   */
  window.docscanOcr = function (dataUrl, onProgress) {
    _currentOnProgress = onProgress || null;
    return ensureWorker().then(function (worker) {
      return worker.recognize(dataUrl);
    }).then(function (res) {
      var data = (res && res.data) || {};
      return {
        text: data.text || '',
        confidence: (typeof data.confidence === 'number') ? data.confidence : 0,
      };
    }).finally(function () {
      _currentOnProgress = null;
    });
  };
})();
