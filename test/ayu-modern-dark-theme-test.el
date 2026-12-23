;;; ayu-modern-dark-theme-test.el --- Tests for ayu-modern-dark-theme -*- lexical-binding: t; -*-

;;; Commentary:

;; Run with `make test'.

;;; Code:

(require 'ert)
(require 'cl-lib)

(defconst ayu-modern-dark-test-root
  (file-name-directory
   (directory-file-name (file-name-directory (or load-file-name
                                                 buffer-file-name))))
  "Root of the theme checkout.")

(add-to-list 'custom-theme-load-path ayu-modern-dark-test-root)
(load (expand-file-name "ayu-modern-dark-theme" ayu-modern-dark-test-root)
      nil t)

(defvar ayu-modern-dark-modeline-status)
(defvar ayu-modern-dark-modeline-status-foreground)
(declare-function ayu-modern-dark--blend "ayu-modern-dark-theme")

(defconst ayu-modern-dark-test-hex-re "\\`#[0-9a-f]\\{6\\}\\'"
  "Regexp every colour emitted by the theme must match.")

(defconst ayu-modern-dark-test-colour-props
  '(:foreground :background :distant-foreground :color)
  "Face attributes (or nested plist keys) that hold a colour.")

(defun ayu-modern-dark-test--reload ()
  "Load the theme from scratch so user options are re-read."
  (mapc #'disable-theme custom-enabled-themes)
  (put 'ayu-modern-dark 'theme-settings nil)
  (load (expand-file-name "ayu-modern-dark-theme" ayu-modern-dark-test-root)
        nil t)
  (load-theme 'ayu-modern-dark t))

(defun ayu-modern-dark-test--face-settings ()
  "Return the theme's face settings as (FACE . SPEC)."
  (cl-loop for (kind name _theme value) in (get 'ayu-modern-dark 'theme-settings)
           when (eq kind 'theme-face) collect (cons name value)))

(defun ayu-modern-dark-test--attrs (spec)
  "Return the attribute plist of the first clause of face SPEC.
Handles both the (DISPLAY . PLIST) and (DISPLAY PLIST) forms."
  (let ((attrs (cdr (car spec))))
    (if (keywordp (car attrs)) attrs (car attrs))))

(defun ayu-modern-dark-test--colours (plist)
  "Collect all colour values found in PLIST, recursing into sub-plists."
  (cl-loop for (key val) on plist by #'cddr
           when (and (memq key ayu-modern-dark-test-colour-props) (stringp val))
           collect val
           when (and (consp val) (keywordp (car val)))
           append (ayu-modern-dark-test--colours val)))

(ert-deftest ayu-modern-dark-test-blend ()
  "Alpha blending matches the expected flattened colours."
  (should (equal (ayu-modern-dark--blend "#ffffff" "#000000" 1) "#ffffff"))
  (should (equal (ayu-modern-dark--blend "#ffffff" "#000000" 0) "#000000"))
  (should (equal (ayu-modern-dark--blend "#ffffff" "#000000" 0.5) "#808080"))
  (should (equal (ayu-modern-dark--blend "#3388ff" "#0a0c10" 0.25) "#142b4c")))

(ert-deftest ayu-modern-dark-test-loads ()
  "The theme loads, is enabled and is registered as a dark theme."
  (ayu-modern-dark-test--reload)
  (should (memq 'ayu-modern-dark custom-enabled-themes))
  (should (memq 'ayu-modern-dark (custom-available-themes)))
  (should (eq (plist-get (get 'ayu-modern-dark 'theme-properties)
                         :background-mode)
              'dark)))

(ert-deftest ayu-modern-dark-test-default-face ()
  "The default face carries the editor colours."
  (ayu-modern-dark-test--reload)
  (let ((attrs (ayu-modern-dark-test--attrs
                (alist-get 'default (ayu-modern-dark-test--face-settings)))))
    (should (equal (plist-get attrs :background) "#0a0c10"))
    (should (equal (plist-get attrs :foreground) "#bfbdb6"))))

(ert-deftest ayu-modern-dark-test-region-face ()
  "The region stands out and keeps low-contrast text readable."
  (ayu-modern-dark-test--reload)
  (let ((attrs (ayu-modern-dark-test--attrs
                (alist-get 'region (ayu-modern-dark-test--face-settings)))))
    (should (equal (plist-get attrs :background) "#1a3e70"))
    (should (equal (plist-get attrs :distant-foreground) "#bfbdb6"))))

(ert-deftest ayu-modern-dark-test-colours-valid ()
  "Every colour in every face is a lowercase #rrggbb string."
  (ayu-modern-dark-test--reload)
  (dolist (entry (ayu-modern-dark-test--face-settings))
    (dolist (colour (ayu-modern-dark-test--colours
                     (ayu-modern-dark-test--attrs (cdr entry))))
      (should (equal (list (car entry) colour)
                     (list (car entry)
                           (and (string-match-p ayu-modern-dark-test-hex-re
                                                colour)
                                colour)))))))

(ert-deftest ayu-modern-dark-test-no-duplicate-faces ()
  "No face is specified twice."
  (ayu-modern-dark-test--reload)
  (let ((faces (mapcar #'car (ayu-modern-dark-test--face-settings))))
    (should (equal (seq-uniq faces) faces))))

(ert-deftest ayu-modern-dark-test-face-specs-valid ()
  "Every face spec uses known attributes only."
  (ayu-modern-dark-test--reload)
  (let ((known (append '(:inherit :extend :distant-foreground)
                       (mapcar #'car face-attribute-name-alist))))
    (dolist (entry (ayu-modern-dark-test--face-settings))
      (cl-loop for (key _val) on (ayu-modern-dark-test--attrs (cdr entry))
               by #'cddr
               do (should (equal (list (car entry) key)
                                 (list (car entry) (car (memq key known)))))))))

(ert-deftest ayu-modern-dark-test-ansi-vector ()
  "`ansi-color-names-vector' gets eight valid colours."
  (ayu-modern-dark-test--reload)
  (let ((vec (cl-loop for (kind name _theme value)
                      in (get 'ayu-modern-dark 'theme-settings)
                      when (and (eq kind 'theme-value)
                                (eq name 'ansi-color-names-vector))
                      return (eval value t))))
    (should (vectorp vec))
    (should (= (length vec) 8))
    (should (cl-every (lambda (c) (string-match-p ayu-modern-dark-test-hex-re c))
                      vec))))

(ert-deftest ayu-modern-dark-test-modeline-status-options ()
  "The status-block options accept palette names, hex strings and nil."
  (let ((status (lambda ()
                  (ayu-modern-dark-test--attrs
                   (alist-get 'nano-modeline-status
                              (ayu-modern-dark-test--face-settings))))))
    (unwind-protect
        (progn
          (setq ayu-modern-dark-modeline-status 'string
                ayu-modern-dark-modeline-status-foreground nil)
          (ayu-modern-dark-test--reload)
          (should (equal (plist-get (funcall status) :background) "#aad94c"))
          (should (equal (plist-get (funcall status) :foreground) "#0a0c10"))
          (setq ayu-modern-dark-modeline-status "#5e9190"
                ayu-modern-dark-modeline-status-foreground 'markup)
          (ayu-modern-dark-test--reload)
          (should (equal (plist-get (funcall status) :background) "#5e9190"))
          (should (equal (plist-get (funcall status) :foreground) "#f07178")))
      (setq ayu-modern-dark-modeline-status 'accent
            ayu-modern-dark-modeline-status-foreground nil)
      (ayu-modern-dark-test--reload))))

(ert-deftest ayu-modern-dark-test-disable ()
  "Disabling the theme removes it cleanly."
  (ayu-modern-dark-test--reload)
  (disable-theme 'ayu-modern-dark)
  (should-not (memq 'ayu-modern-dark custom-enabled-themes)))

(provide 'ayu-modern-dark-theme-test)

;;; ayu-modern-dark-theme-test.el ends here
