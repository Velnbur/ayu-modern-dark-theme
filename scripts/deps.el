;;; deps.el --- Make development dependencies available -*- lexical-binding: t; -*-

;;; Commentary:

;; Loaded by the Makefile before linting.  If a dependency is already on the
;; `load-path' (e.g. inside `nix develop', where it comes from nixpkgs) it is
;; used as is; otherwise it is installed from MELPA into ./.deps so the
;; user's own ~/.emacs.d is never touched.

;;; Code:

(require 'package)

(defconst deps-packages '(package-lint)
  "Packages needed for development.")

(setq package-user-dir
      (expand-file-name ".deps/elpa"
                        (file-name-directory
                         (directory-file-name
                          (file-name-directory (or load-file-name
                                                   buffer-file-name))))))
(add-to-list 'package-archives '("melpa" . "https://melpa.org/packages/") t)
(package-initialize)

(let ((missing (seq-remove (lambda (p) (locate-library (symbol-name p)))
                           deps-packages)))
  (when missing
    (message "Installing %s into %s" missing package-user-dir)
    (package-refresh-contents)
    (mapc #'package-install missing)))

;;; deps.el ends here
