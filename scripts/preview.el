;;; preview.el --- Try the theme in a clean Emacs -*- lexical-binding: t; -*-

;;; Commentary:

;; Usage: emacs -Q -l scripts/preview.el   (or `make preview')
;;
;; Loads the theme from this checkout, not from any installed copy, and
;; opens a few buffers that exercise common faces.  Edit the theme, then
;; M-x ayu-modern-dark-preview-reload to see the change.

;;; Code:

(defconst ayu-modern-dark-preview-root
  (file-name-directory
   (directory-file-name (file-name-directory (or load-file-name
                                                 buffer-file-name))))
  "Root of the theme checkout.")

(add-to-list 'custom-theme-load-path ayu-modern-dark-preview-root)
(setq custom-safe-themes t
      inhibit-startup-screen t)

(defun ayu-modern-dark-preview-reload ()
  "Reload the theme from the checkout, picking up any edits."
  (interactive)
  (disable-theme 'ayu-modern-dark)
  (load (expand-file-name "ayu-modern-dark-theme.el"
                          ayu-modern-dark-preview-root)
        nil t)
  (load-theme 'ayu-modern-dark t))

(ayu-modern-dark-preview-reload)

(global-display-line-numbers-mode 1)
(global-hl-line-mode 1)
(show-paren-mode 1)

(find-file (expand-file-name "ayu-modern-dark-theme.el"
                             ayu-modern-dark-preview-root))
(split-window-right)
(other-window 1)
(list-faces-display)
(other-window 1)

;;; preview.el ends here
