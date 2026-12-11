;;; lint.el --- Run checkdoc and package-lint -*- lexical-binding: t; -*-

;;; Commentary:

;; Usage: emacs -Q --batch -l scripts/deps.el -l scripts/lint.el FILE...
;;
;; Exits non-zero if checkdoc or package-lint report anything.

;;; Code:

(require 'checkdoc)
(require 'package-lint)

(defvar lint-failed nil
  "Non-nil once any check has reported a problem.")

(defun lint-checkdoc (file)
  "Run checkdoc on FILE, recording any warnings."
  (let ((checkdoc-diagnostic-buffer "*lint-checkdoc*")
        (checkdoc-arguments-in-order-flag nil)
        (checkdoc-verb-check-experimental-flag nil)
        (checkdoc-spellcheck-documentation-flag nil))
    (when (get-buffer checkdoc-diagnostic-buffer)
      (kill-buffer checkdoc-diagnostic-buffer))
    (with-current-buffer (find-file-noselect file)
      (checkdoc-current-buffer t))
    (let ((buf (get-buffer checkdoc-diagnostic-buffer)))
      (when buf
        (with-current-buffer buf
          (goto-char (point-min))
          ;; The buffer always starts with a header line per run; only
          ;; lines that look like FILE:LINE: diagnostics are problems.
          (while (re-search-forward "^\\([^ \n][^:\n]*:[0-9]+: .*\\)$" nil t)
            (setq lint-failed t)
            (message "checkdoc: %s" (match-string 1))))))))

(defun lint-package-lint (file)
  "Run package-lint on FILE, recording any errors or warnings."
  (with-current-buffer (find-file-noselect file)
    (dolist (issue (package-lint-buffer))
      (pcase-let ((`(,line ,col ,type ,msg) issue))
        (setq lint-failed t)
        (message "package-lint: %s:%d:%d: %s: %s"
                 (file-name-nondirectory file) line col type msg)))))

(dolist (file command-line-args-left)
  (message "Linting %s" file)
  (lint-checkdoc file)
  (lint-package-lint file))
(setq command-line-args-left nil)

(if lint-failed
    (kill-emacs 1)
  (message "Lint OK"))

;;; lint.el ends here
