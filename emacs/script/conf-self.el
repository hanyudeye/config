;;; conf-self.el --- 自定义配置（个人环境相关） -*- lexical-binding: t; -*-

;;; Commentary:
;; 此文件放置与本机环境强相关的配置（路径、外部程序、浏览器等）。
;; 通用配置请放到 conf-common.el。

;;; Code:

;; ---- 浏览器 & 网页显示 ----
(setq-default
 ;; 浏览器设置：macOS 可用 'open，也可用 eww
 browse-url-browser-function 'eww-browse-url
 ;; eww 去除网页背景色，提升可读性
 shr-use-colors nil

 ;;sdcv 配置弹出框格式
 sdcv-popup-function 'popup-tip

 ;; ---- Shell ----
 ;; shell 默认用 vterm
 shell-default-shell 'vterm
 shell-pop-window-size 30)

;; ---- Org Agenda（个人路径）----
(with-eval-after-load 'org
  (setq org-agenda-files '("~/me/wo/living/time.org"))
  ;; 默认用日视图
  (setq org-agenda-span 'day))

;; ---- Treemacs：用外部程序打开特定文件 ----
(with-eval-after-load 'treemacs
  (treemacs-define-RET-action 'file-node-open
                              (lambda (path &rest _)
                                (cond
                                 ;; PDF 用外部程序打开（macOS 用 open）
                                 ((string-suffix-p ".pdf" path)
                                  (start-process "external-pdf" nil "open" path))
                                 ;; 音视频用外部程序打开（macOS 用 open）
                                 ((or (string-suffix-p ".mp3" path)
                                      (string-suffix-p ".mp4" path)
                                      (string-suffix-p ".m4a" path))
                                  (start-process "external-media" nil "open" path))
                                 ;; 其他文件走默认行为
                                 (t (find-file path))))))

;; ---- RSS 头部 ----
(setq elfeed-search-header-function #'elfeed-search--header)

;;配置Windows全局剪切板
;; (setq select-enable-clipboard t
;;       interprogram-cut-function
;;       (lambda (text &optional _)
;;         (let ((proc (start-process "clip" nil "sh" "-c" "iconv -t UTF-16LE | clip.exe")))
;;           (process-send-string proc text)
;;           (process-send-eof proc))))

;;适配wsl 和 linux
;;my/wsl-p：优先看 WSL_DISTRO_NAME，兜底读 /proc/sys/kernel/osrelease 是否含 microsoft。
;;Linux 终端需系统有 wl-copy（wl-clipboard）或 xclip；GUI Emacs 一般原生支持无需此段。

(defun my/wsl-p ()
  (and (eq system-type 'gnu/linux)
       (or (getenv "WSL_DISTRO_NAME")
           (let ((f "/proc/sys/kernel/osrelease"))
             (and (file-readable-p f)
                  (with-temp-buffer
                    (insert-file-contents f)
                    (let ((case-fold-search t))
                      (goto-char (point-min))
                      (re-search-forward "microsoft" nil t))))))))

(setq select-enable-clipboard t)

(cond
 ((and (my/wsl-p) (executable-find "clip.exe"))
  (setq interprogram-cut-function
        (lambda (text &optional _)
          (let ((p (start-process  "clip" nil "sh" "-c" "iconv -t UTF-16LE | clip.exe")))
            (process-send-string p (replace-regexp-in-string "\n" "\r\n" text t t))
            (process-send-eof p)))))
 ((and (eq system-type 'gnu/linux) (not (display-graphic-p)))
  (cond
   ((executable-find "wl-copy")
    (setq interprogram-cut-function
          (lambda (text &optional _)
            (let ((p (start-process "wl-copy" nil "wl-copy")))
              (process-send-string p text) (process-send-eof p)))))
   ((and (executable-find "xclip") (require 'xclip nil t))
    (xclip-mode 1)))))


(provide 'conf-self)
;;; conf-self.el ends here
