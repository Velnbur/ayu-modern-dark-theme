;;; check-indent.el --- Verify files are indented the Emacs way -*- lexical-binding: t; -*-

;;; Commentary:

;; Usage: emacs -Q --batch -l scripts/check-indent.el FILE...
;;
;; Re-indents each FILE in `emacs-lisp-mode' and reports the lines that
;; change.  Set FIX=1 in the environment to write the result back instead.

;;; Code:

(defvar check-indent-failed nil
  "Non-nil once a file was found to be mis-indented.")

(defun check-indent-file (file fix)
  "Report lines of FILE whose indentation is wrong; rewrite FILE if FIX."
  (with-temp-buffer
    (insert-file-contents file)
    (emacs-lisp-mode)
    (setq-local indent-tabs-mode nil)
    (let ((original (buffer-string)))
      (let ((inhibit-message t))
        (indent-region (point-min) (point-max)))
      (unless (string= original (buffer-string))
        (if fix
            (progn (write-region nil nil file)
                   (message "Re-indented %s" file))
          (setq check-indent-failed t)
          (let ((old (split-string original "\n"))
                (new (split-string (buffer-string) "\n"))
                (n 1))
            (while (and old new)
              (unless (string= (car old) (car new))
                (message "%s:%d: wrong indentation\n  have: %s\n  want: %s"
                         file n (car old) (car new)))
              (setq old (cdr old) new (cdr new) n (1+ n)))))))))

(let ((fix (member (getenv "FIX") '("1" "true" "yes"))))
  (dolist (file command-line-args-left)
    (check-indent-file file fix)))
(setq command-line-args-left nil)

(if check-indent-failed
    (progn (message "Run `make indent' to fix.") (kill-emacs 1))
  (message "Indentation OK"))

;;; check-indent.el ends here
