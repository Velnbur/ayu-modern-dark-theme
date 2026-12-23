;;; ayu-modern-dark-theme.el --- A modern take on ayu dark -*- lexical-binding: t; -*-

;; Copyright (C) 2026 Velnbur

;; Author: Velnbur
;; Maintainer: Velnbur
;; URL: https://github.com/Velnbur/ayu-modern-dark-theme
;; Version: 0.1.0
;; Package-Requires: ((emacs "29.1"))
;; Keywords: faces, themes
;; SPDX-License-Identifier: GPL-3.0-or-later

;; This file is not part of GNU Emacs.

;; This program is free software: you can redistribute it and/or modify
;; it under the terms of the GNU General Public License as published by
;; the Free Software Foundation, either version 3 of the License, or
;; (at your option) any later version.

;; This program is distributed in the hope that it will be useful,
;; but WITHOUT ANY WARRANTY; without even the implied warranty of
;; MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
;; GNU General Public License for more details.

;; You should have received a copy of the GNU General Public License
;; along with this program.  If not, see <https://www.gnu.org/licenses/>.

;;; Commentary:

;; A dark theme following the current ayu "dark" palette
;; (https://github.com/ayu-theme/ayu-colors, themes/dark.yaml), as opposed
;; to the older one still used by ayu-vim and the MELPA `ayu-theme'.
;;
;; The upstream palette is defined with alpha channels (selection, line
;; numbers, indent guides, ...).  Emacs faces have no alpha, so those colours
;; are blended against the background they sit on when the theme loads; see
;; `ayu-modern-dark--blend'.
;;
;; Tuned for the tree-sitter modes (`treesit-font-lock-level' 4), with the
;; classic font-lock faces covered for everything else.
;;
;; Usage:
;;
;;   (load-theme 'ayu-modern-dark t)

;;; Code:

(require 'cl-lib)

(defun ayu-modern-dark--blend (color base alpha)
  "Return COLOR laid over BASE with opacity ALPHA, as a #rrggbb string."
  (let ((c (color-values-from-color-spec color))
        (b (color-values-from-color-spec base)))
    (apply #'format "#%02x%02x%02x"
           (cl-mapcar (lambda (x y)
                        (round (/ (+ (* alpha x) (* (- 1 alpha) y)) 257.0)))
                      c b))))

(defgroup ayu-modern-dark nil
  "A modern take on the ayu dark colour scheme."
  :group 'faces
  :prefix "ayu-modern-dark-")

(defconst ayu-modern-dark--colour-choice
  '(choice (const :tag "Accent (gold)" accent)
           (const :tag "Keyword (orange)" keyword)
           (const :tag "Function (yellow)" func)
           (const :tag "Entity (blue)" entity)
           (const :tag "Tag (cyan)" tag)
           (const :tag "String (green)" string)
           (const :tag "Regexp (teal)" regexp)
           (const :tag "Markup (red)" markup)
           (const :tag "Constant (purple)" constant)
           (const :tag "Special (peach)" special)
           (const :tag "Operator (coral)" operator)
           (string :tag "Hex colour"))
  "Customize type for an ayu palette colour or an explicit hex string.")

(defcustom ayu-modern-dark-modeline-status 'accent
  "Background of the nano-modeline status block (RW / RO / **).
Either the name of an ayu palette colour or a hex string such as
\"#5e9190\".  Takes effect when the theme is (re)loaded."
  :type ayu-modern-dark--colour-choice
  :group 'ayu-modern-dark)

(defcustom ayu-modern-dark-modeline-status-foreground nil
  "Foreground of the nano-modeline status block.
nil uses the editor background, which reads well on any of the bright
palette colours.  Otherwise a palette colour name or a hex string."
  :type `(choice (const :tag "Editor background" nil)
                 ,@(cdr ayu-modern-dark--colour-choice))
  :group 'ayu-modern-dark)

(deftheme ayu-modern-dark
  "A modern take on the ayu dark colour scheme."
  :background-mode 'dark
  :kind 'color-scheme)

(let* ((class '((class color) (min-colors 256)))
       (blend #'ayu-modern-dark--blend)

       ;; Surfaces.  Darker than upstream (editor.bg #10141c), close to
       ;; black like Zed's dark themes, with ayu's faint blue tint kept.
       (bg        "#0a0c10")            ; editor background
       (bg-ui     "#07080b")            ; sunk: inactive mode line, org blocks
       (bg-panel  "#101318")            ; mode line, header line
       (bg-popup  "#0d0f14")            ; company, tooltips
       (bg-line   "#12151b")            ; current line
       (ui-line   "#181b22")            ; borders, window dividers

       ;; Foregrounds.
       (fg        "#bfbdb6")            ; editor.fg
       (fg-ui     "#5a6378")            ; ui.fg
       (fg-dim    (funcall blend fg bg 0.72))

       ;; Syntax.
       (tag       "#39bae6")
       (func      "#ffb454")
       (entity    "#59c2ff")
       (string    "#aad94c")
       (regexp    "#95e6cb")
       (markup    "#f07178")
       (keyword   "#ff8f40")
       (special   "#e6c08a")
       (comment   "#5a6673")
       (constant  "#d2a6ff")
       (operator  "#f29668")

       ;; Common / VCS.
       (accent    "#e6b450")
       (err       "#d95757")
       (added     "#70bf56")
       (modified  "#73b8ff")
       (removed   "#f26d78")

       ;; Terminal (normal variants are the syntax colours, 0.07 darker).
       (term-red     "#e6495a")
       (term-green   "#97c142")
       (term-yellow  "#e89d37")
       (term-blue    "#17acf2")
       (term-magenta "#c385fe")
       (term-cyan    "#84ceb5")

       ;; Alpha colours, flattened.
       (selection      (funcall blend "#3388ff" bg 0.25))
       ;; Stronger than upstream's 0.25, which is barely visible on our
       ;; darker background.
       (region-bg      (funcall blend "#3388ff" bg 0.4))
       (selection-dim  (funcall blend "#80b5ff" bg 0.15))
       (ui-selection   (funcall blend "#475266" bg 0.45))
       (find-match     "#4c4126")
       (find-match-dim (funcall blend find-match bg 0.5))
       (line-number    (funcall blend fg-ui bg 0.65))
       (guide          (funcall blend fg-ui bg 0.26))
       (paren-bg       (funcall blend fg-ui bg 0.3))
       (added-bg       (funcall blend added bg 0.12))
       (added-bg-hi    (funcall blend added bg 0.28))
       (removed-bg     (funcall blend removed bg 0.12))
       (removed-bg-hi  (funcall blend removed bg 0.28))
       (modified-bg    (funcall blend modified bg 0.12))
       (err-bg         (funcall blend err bg 0.25))

       ;; User options that pick a palette colour.
       (palette `((accent . ,accent) (keyword . ,keyword) (func . ,func)
                  (entity . ,entity) (tag . ,tag) (string . ,string)
                  (regexp . ,regexp) (markup . ,markup)
                  (constant . ,constant) (special . ,special)
                  (operator . ,operator)))
       (resolve (lambda (c default)
                  (cond ((stringp c) c)
                        ((alist-get c palette))
                        (t default))))
       (status-bg (funcall resolve ayu-modern-dark-modeline-status accent))
       (status-fg (funcall resolve ayu-modern-dark-modeline-status-foreground bg)))

  (custom-theme-set-faces
   'ayu-modern-dark

   ;;;; Basics
   `(default ((,class (:foreground ,fg :background ,bg))))
   `(cursor ((,class (:background ,accent))))
   ;; The distant foreground keeps comments readable while selected.
   `(region ((,class (:background ,region-bg :distant-foreground ,fg :extend t))))
   `(secondary-selection ((,class (:background ,selection-dim :extend t))))
   `(hl-line ((,class (:background ,bg-line :extend t))))
   `(highlight ((,class (:background ,ui-selection))))
   `(shadow ((,class (:foreground ,fg-ui))))
   `(fringe ((,class (:foreground ,fg-ui :background ,bg))))
   `(vertical-border ((,class (:foreground ,ui-line))))
   `(border ((,class (:background ,ui-line))))
   `(internal-border ((,class (:background ,bg-ui))))
   `(child-frame-border ((,class (:background ,ui-line))))
   `(window-divider ((,class (:foreground ,ui-line))))
   `(window-divider-first-pixel ((,class (:foreground ,ui-line))))
   `(window-divider-last-pixel ((,class (:foreground ,ui-line))))
   `(minibuffer-prompt ((,class (:foreground ,accent :weight bold))))
   `(link ((,class (:foreground ,entity :underline t))))
   `(link-visited ((,class (:foreground ,constant :underline t))))
   `(button ((,class (:inherit link))))
   `(error ((,class (:foreground ,err :weight bold))))
   `(warning ((,class (:foreground ,func :weight bold))))
   `(success ((,class (:foreground ,string :weight bold))))
   `(escape-glyph ((,class (:foreground ,regexp))))
   `(homoglyph ((,class (:foreground ,regexp))))
   `(nobreak-space ((,class (:foreground ,regexp :underline t))))
   `(trailing-whitespace ((,class (:background ,err-bg))))
   `(tooltip ((,class (:foreground ,fg :background ,bg-popup))))
   `(help-key-binding ((,class (:foreground ,func :background ,bg-panel :box (:line-width (-1 . -1) :color ,ui-line)))))
   `(header-line ((,class (:foreground ,fg :background ,bg-panel))))
   `(header-line-highlight ((,class (:foreground ,accent))))
   `(fill-column-indicator ((,class (:foreground ,guide))))

   ;;;; Mode line
   `(mode-line ((,class (:foreground ,fg :background ,bg-panel :box (:line-width 4 :color ,bg-panel)))))
   `(mode-line-active ((,class (:inherit mode-line))))
   `(mode-line-inactive ((,class (:foreground ,fg-ui :background ,bg-ui :box (:line-width 4 :color ,bg-ui)))))
   `(mode-line-buffer-id ((,class (:weight bold))))
   `(mode-line-emphasis ((,class (:foreground ,accent :weight bold))))
   `(mode-line-highlight ((,class (:foreground ,accent))))
   `(nano-modeline-active ((,class (:foreground ,fg :background ,bg-panel :box (:line-width 1 :color ,bg)))))
   `(nano-modeline-inactive ((,class (:foreground ,fg-ui :background ,bg-ui :box (:line-width 1 :color ,bg)))))
   `(nano-modeline-status ((,class (:foreground ,status-fg :background ,status-bg :weight bold))))

   ;;;; Line numbers & parens
   `(line-number ((,class (:foreground ,line-number :background ,bg))))
   `(line-number-current-line ((,class (:foreground ,fg :background ,bg-line))))
   `(line-number-major-tick ((,class (:foreground ,fg-ui :weight bold))))
   `(line-number-minor-tick ((,class (:foreground ,line-number))))
   `(show-paren-match ((,class (:background ,paren-bg :weight bold))))
   `(show-paren-mismatch ((,class (:foreground ,bg :background ,err))))

   ;;;; Search
   `(isearch ((,class (:foreground ,bg :background ,accent :weight bold))))
   `(isearch-fail ((,class (:foreground ,err :background ,err-bg))))
   `(lazy-highlight ((,class (:foreground ,fg :background ,find-match))))
   `(match ((,class (:foreground ,accent :background ,find-match-dim))))
   `(query-replace ((,class (:inherit isearch))))

   ;;;; Syntax (font-lock and tree-sitter)
   `(font-lock-comment-face ((,class (:foreground ,comment :slant italic))))
   `(font-lock-comment-delimiter-face ((,class (:inherit font-lock-comment-face))))
   `(font-lock-doc-face ((,class (:foreground ,comment :slant italic))))
   `(font-lock-doc-markup-face ((,class (:foreground ,special :slant italic))))
   `(font-lock-string-face ((,class (:foreground ,string))))
   `(font-lock-regexp-face ((,class (:foreground ,regexp))))
   `(font-lock-regexp-grouping-backslash ((,class (:foreground ,regexp :weight bold))))
   `(font-lock-regexp-grouping-construct ((,class (:foreground ,regexp :weight bold))))
   `(font-lock-escape-face ((,class (:foreground ,regexp))))
   `(font-lock-keyword-face ((,class (:foreground ,keyword))))
   `(font-lock-builtin-face ((,class (:foreground ,tag))))
   `(font-lock-type-face ((,class (:foreground ,entity))))
   `(font-lock-function-name-face ((,class (:foreground ,func))))
   `(font-lock-function-call-face ((,class (:foreground ,func))))
   `(font-lock-variable-name-face ((,class (:foreground ,fg))))
   `(font-lock-variable-use-face ((,class (:foreground ,fg))))
   `(font-lock-property-name-face ((,class (:foreground ,markup))))
   `(font-lock-property-use-face ((,class (:foreground ,markup))))
   `(font-lock-constant-face ((,class (:foreground ,constant))))
   `(font-lock-number-face ((,class (:foreground ,constant))))
   `(font-lock-preprocessor-face ((,class (:foreground ,special))))
   `(font-lock-operator-face ((,class (:foreground ,operator))))
   `(font-lock-negation-char-face ((,class (:foreground ,operator))))
   `(font-lock-bracket-face ((,class (:foreground ,fg-dim))))
   `(font-lock-delimiter-face ((,class (:foreground ,fg-dim))))
   `(font-lock-punctuation-face ((,class (:foreground ,fg-dim))))
   `(font-lock-misc-punctuation-face ((,class (:foreground ,operator))))
   `(font-lock-warning-face ((,class (:foreground ,func :weight bold))))

   ;;;; Completion: built-in, vertico, orderless, marginalia, company
   `(completions-common-part ((,class (:foreground ,accent))))
   `(completions-first-difference ((,class (:foreground ,fg :weight bold))))
   `(completions-annotations ((,class (:foreground ,comment :slant italic))))
   `(completions-highlight ((,class (:background ,selection))))
   `(vertico-current ((,class (:background ,selection :extend t))))
   `(vertico-group-title ((,class (:foreground ,comment :slant italic))))
   `(vertico-group-separator ((,class (:foreground ,ui-line :strike-through t))))
   `(orderless-match-face-0 ((,class (:foreground ,accent :weight bold))))
   `(orderless-match-face-1 ((,class (:foreground ,entity :weight bold))))
   `(orderless-match-face-2 ((,class (:foreground ,constant :weight bold))))
   `(orderless-match-face-3 ((,class (:foreground ,string :weight bold))))
   `(marginalia-documentation ((,class (:foreground ,comment :slant italic))))
   `(marginalia-key ((,class (:foreground ,func))))
   `(consult-file ((,class (:foreground ,fg))))
   `(consult-preview-line ((,class (:background ,bg-line :extend t))))
   `(company-tooltip ((,class (:foreground ,fg :background ,bg-popup))))
   `(company-tooltip-selection ((,class (:background ,selection))))
   `(company-tooltip-common ((,class (:foreground ,accent))))
   `(company-tooltip-common-selection ((,class (:foreground ,accent :weight bold))))
   `(company-tooltip-annotation ((,class (:foreground ,comment))))
   `(company-tooltip-annotation-selection ((,class (:foreground ,fg-dim))))
   `(company-tooltip-scrollbar-track ((,class (:background ,bg-panel))))
   `(company-tooltip-scrollbar-thumb ((,class (:background ,fg-ui))))
   `(company-preview ((,class (:foreground ,comment))))
   `(company-preview-common ((,class (:foreground ,comment :underline t))))

   ;;;; which-key, perspective, helpful
   `(which-key-key-face ((,class (:foreground ,func))))
   `(which-key-separator-face ((,class (:foreground ,comment))))
   `(which-key-command-description-face ((,class (:foreground ,fg))))
   `(which-key-group-description-face ((,class (:foreground ,entity))))
   `(which-key-local-map-description-face ((,class (:foreground ,tag))))
   `(persp-selected-face ((,class (:foreground ,accent :weight bold))))

   ;;;; Diagnostics: flycheck, flymake, eglot
   `(flycheck-error ((,class (:underline (:style wave :color ,err)))))
   `(flycheck-warning ((,class (:underline (:style wave :color ,func)))))
   `(flycheck-info ((,class (:underline (:style wave :color ,tag)))))
   `(flycheck-fringe-error ((,class (:foreground ,err))))
   `(flycheck-fringe-warning ((,class (:foreground ,func))))
   `(flycheck-fringe-info ((,class (:foreground ,tag))))
   `(flymake-error ((,class (:underline (:style wave :color ,err)))))
   `(flymake-warning ((,class (:underline (:style wave :color ,func)))))
   `(flymake-note ((,class (:underline (:style wave :color ,tag)))))
   `(eglot-highlight-symbol-face ((,class (:background ,selection-dim))))
   `(eglot-inlay-hint-face ((,class (:foreground ,fg-ui :height 0.9))))
   `(eglot-diagnostic-tag-unnecessary-face ((,class (:foreground ,fg-ui))))
   `(eglot-diagnostic-tag-deprecated-face ((,class (:foreground ,fg-ui :strike-through t))))

   ;;;; Diffs & magit
   `(diff-added ((,class (:foreground ,added :background ,added-bg :extend t))))
   `(diff-removed ((,class (:foreground ,removed :background ,removed-bg :extend t))))
   `(diff-changed ((,class (:foreground ,modified :background ,modified-bg :extend t))))
   `(diff-refine-added ((,class (:background ,added-bg-hi))))
   `(diff-refine-removed ((,class (:background ,removed-bg-hi))))
   `(diff-indicator-added ((,class (:foreground ,added))))
   `(diff-indicator-removed ((,class (:foreground ,removed))))
   `(diff-header ((,class (:foreground ,fg :background ,bg-panel))))
   `(diff-file-header ((,class (:foreground ,entity :background ,bg-panel :weight bold))))
   `(diff-hunk-header ((,class (:foreground ,tag :background ,bg-panel))))
   `(magit-section-highlight ((,class (:background ,bg-line :extend t))))
   `(magit-section-heading ((,class (:foreground ,keyword :weight bold))))
   `(magit-section-heading-selection ((,class (:foreground ,accent))))
   `(magit-branch-local ((,class (:foreground ,entity))))
   `(magit-branch-remote ((,class (:foreground ,string))))
   `(magit-branch-current ((,class (:foreground ,entity :weight bold :box (:line-width -1)))))
   `(magit-tag ((,class (:foreground ,special))))
   `(magit-hash ((,class (:foreground ,comment))))
   `(magit-dimmed ((,class (:foreground ,fg-ui))))
   `(magit-filename ((,class (:foreground ,fg))))
   `(magit-diff-file-heading ((,class (:foreground ,fg :weight bold))))
   `(magit-diff-file-heading-highlight ((,class (:background ,bg-line :weight bold))))
   `(magit-diff-hunk-heading ((,class (:foreground ,fg-ui :background ,bg-panel :extend t))))
   `(magit-diff-hunk-heading-highlight ((,class (:foreground ,fg :background ,ui-selection :extend t))))
   `(magit-diff-context ((,class (:foreground ,fg-dim :extend t))))
   `(magit-diff-context-highlight ((,class (:foreground ,fg :background ,bg-line :extend t))))
   `(magit-diff-added ((,class (:foreground ,added :background ,added-bg :extend t))))
   `(magit-diff-added-highlight ((,class (:foreground ,added :background ,added-bg :extend t))))
   `(magit-diff-removed ((,class (:foreground ,removed :background ,removed-bg :extend t))))
   `(magit-diff-removed-highlight ((,class (:foreground ,removed :background ,removed-bg :extend t))))
   `(magit-diffstat-added ((,class (:foreground ,added))))
   `(magit-diffstat-removed ((,class (:foreground ,removed))))
   `(magit-log-author ((,class (:foreground ,special))))
   `(magit-log-date ((,class (:foreground ,comment))))
   `(magit-process-ok ((,class (:foreground ,string :weight bold))))
   `(magit-process-ng ((,class (:foreground ,err :weight bold))))

   ;;;; Org
   `(org-level-1 ((,class (:foreground ,keyword :weight bold :height 1.2))))
   `(org-level-2 ((,class (:foreground ,entity :weight bold :height 1.1))))
   `(org-level-3 ((,class (:foreground ,func :weight bold))))
   `(org-level-4 ((,class (:foreground ,constant))))
   `(org-level-5 ((,class (:foreground ,tag))))
   `(org-level-6 ((,class (:foreground ,string))))
   `(org-level-7 ((,class (:foreground ,special))))
   `(org-level-8 ((,class (:foreground ,regexp))))
   `(org-document-title ((,class (:foreground ,fg :weight bold :height 1.3))))
   `(org-document-info ((,class (:foreground ,fg-dim))))
   `(org-document-info-keyword ((,class (:foreground ,comment))))
   `(org-meta-line ((,class (:foreground ,comment))))
   `(org-block ((,class (:background ,bg-ui :extend t))))
   `(org-block-begin-line ((,class (:foreground ,comment :background ,bg-ui :extend t))))
   `(org-block-end-line ((,class (:inherit org-block-begin-line))))
   `(org-code ((,class (:foreground ,special))))
   `(org-verbatim ((,class (:foreground ,string))))
   `(org-quote ((,class (:slant italic :background ,bg-ui :extend t))))
   `(org-link ((,class (:inherit link))))
   `(org-todo ((,class (:foreground ,markup :weight bold))))
   `(org-done ((,class (:foreground ,comment :weight bold))))
   `(org-headline-done ((,class (:foreground ,comment))))
   `(org-date ((,class (:foreground ,constant))))
   `(org-tag ((,class (:foreground ,comment :weight normal))))
   `(org-table ((,class (:foreground ,fg-dim))))
   `(org-formula ((,class (:foreground ,operator))))
   `(org-checkbox ((,class (:foreground ,accent))))
   `(org-special-keyword ((,class (:foreground ,comment))))
   `(org-drawer ((,class (:foreground ,comment))))
   `(org-ellipsis ((,class (:foreground ,comment))))
   `(org-agenda-structure ((,class (:foreground ,keyword :weight bold))))
   `(org-agenda-date ((,class (:foreground ,entity))))
   `(org-agenda-date-today ((,class (:foreground ,accent :weight bold))))
   `(org-agenda-date-weekend ((,class (:foreground ,fg-ui))))
   `(org-scheduled ((,class (:foreground ,fg))))
   `(org-scheduled-today ((,class (:foreground ,string))))
   `(org-upcoming-deadline ((,class (:foreground ,func))))
   `(org-warning ((,class (:foreground ,err))))

   ;;;; Dired, compilation, misc
   `(dired-directory ((,class (:foreground ,entity))))
   `(dired-symlink ((,class (:foreground ,regexp))))
   `(dired-header ((,class (:foreground ,keyword :weight bold))))
   `(dired-flagged ((,class (:foreground ,err))))
   `(dired-marked ((,class (:foreground ,accent :weight bold))))
   `(compilation-info ((,class (:foreground ,string))))
   `(compilation-warning ((,class (:foreground ,func))))
   `(compilation-error ((,class (:foreground ,err))))
   `(compilation-line-number ((,class (:foreground ,constant))))
   `(compilation-column-number ((,class (:foreground ,constant))))
   `(whitespace-space ((,class (:foreground ,guide))))
   `(whitespace-tab ((,class (:foreground ,guide))))
   `(whitespace-newline ((,class (:foreground ,guide))))
   `(whitespace-trailing ((,class (:background ,err-bg))))
   `(whitespace-line ((,class (:background ,err-bg))))
   `(tab-bar ((,class (:foreground ,fg-ui :background ,bg-ui))))
   `(tab-bar-tab ((,class (:foreground ,fg :background ,bg))))
   `(tab-bar-tab-inactive ((,class (:foreground ,fg-ui :background ,bg-ui))))
   `(tab-line ((,class (:foreground ,fg-ui :background ,bg-ui))))
   `(widget-field ((,class (:background ,bg-panel))))
   `(custom-variable-tag ((,class (:foreground ,entity :weight bold))))
   `(custom-group-tag ((,class (:foreground ,keyword :weight bold))))
   `(custom-state ((,class (:foreground ,string))))

   ;;;; Terminal colours (ansi-color, vterm inherits these)
   `(ansi-color-black ((,class (:foreground ,bg-ui :background ,bg-ui))))
   `(ansi-color-red ((,class (:foreground ,term-red :background ,term-red))))
   `(ansi-color-green ((,class (:foreground ,term-green :background ,term-green))))
   `(ansi-color-yellow ((,class (:foreground ,term-yellow :background ,term-yellow))))
   `(ansi-color-blue ((,class (:foreground ,term-blue :background ,term-blue))))
   `(ansi-color-magenta ((,class (:foreground ,term-magenta :background ,term-magenta))))
   `(ansi-color-cyan ((,class (:foreground ,term-cyan :background ,term-cyan))))
   `(ansi-color-white ((,class (:foreground ,fg :background ,fg))))
   `(ansi-color-bright-black ((,class (:foreground ,comment :background ,comment))))
   `(ansi-color-bright-red ((,class (:foreground ,markup :background ,markup))))
   `(ansi-color-bright-green ((,class (:foreground ,string :background ,string))))
   `(ansi-color-bright-yellow ((,class (:foreground ,func :background ,func))))
   `(ansi-color-bright-blue ((,class (:foreground ,entity :background ,entity))))
   `(ansi-color-bright-magenta ((,class (:foreground ,constant :background ,constant))))
   `(ansi-color-bright-cyan ((,class (:foreground ,regexp :background ,regexp))))
   `(ansi-color-bright-white ((,class (:foreground "#ffffff" :background "#ffffff")))))

  (custom-theme-set-variables
   'ayu-modern-dark
   `(ansi-color-names-vector
     [,bg-ui ,term-red ,term-green ,term-yellow ,term-blue ,term-magenta ,term-cyan ,fg])))

;;;###autoload
(when load-file-name
  (add-to-list 'custom-theme-load-path
               (file-name-as-directory (file-name-directory load-file-name))))

(provide-theme 'ayu-modern-dark)

;;; ayu-modern-dark-theme.el ends here
