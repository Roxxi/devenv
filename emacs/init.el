;;; init.el --- Roxxi's Emacs configuration  -*- lexical-binding: t; -*-
;;
;; Location: ~/.config/emacs/init.el  (XDG-native; no ~/.emacs, no ~/.emacs.d)
;;
;; Self-contained: everything that used to come from the vendored
;; "danger-emacs" tree is either inlined below (the generic bits) or
;; installed cleanly from MELPA on first launch (the third-party bits).
;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;; macOS key modifiers -- FIRST, so nothing can gate it.
;;; Use the Apple Command key as Meta, leave Option free for special characters.
;;; (Restores the old danger-emacs mac.el.) On the emacsformacosx.com (NS/Cocoa)
;;; build, ns-* are the real variables and mac-* are aliases for them; on the
;;; emacs-mac "Mac port" it's the reverse -- so we set both to cover either build.
(when (eq system-type 'darwin)
  (setq ns-command-modifier 'meta)     ; Cmd    = Meta  (default was 'super)
  (setq ns-option-modifier  nil)       ; Option = normal key (special chars)
  (setq mac-command-modifier 'meta)
  (setq mac-option-modifier  nil)
  ;; Don't open a separate frame per file on the command line (also from mac.el):
  (setq ns-pop-up-frames nil))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;; Package system + first-launch installs
;;;
;;; These were once vendored into danger-emacs; they now live in MELPA, so we
;;; just declare them and install whatever's missing the first time Emacs runs.
(require 'package)
(setq package-archives
      '(("gnu"    . "https://elpa.gnu.org/packages/")
        ("nongnu" . "https://elpa.nongnu.org/nongnu/")
        ("melpa"  . "https://melpa.org/packages/")))
(package-initialize)

(defvar my/packages
  '(bar-cursor          ; bar (not box) cursor
    graphviz-dot-mode   ; .dot / graphviz
    yaml-mode           ; .yml / .yaml
    markdown-mode       ; .md (gfm)
    clojure-mode        ; Clojure
    cider               ; Clojure REPL (replaces the old nrepl/slime setup)
    sql-indent          ; better SQL indentation
    magit               ; git porcelain (C-x g)
    diff-hl)            ; live per-line git change markers in the fringe
  "Packages this config expects; installed on first launch if absent.")

(let ((missing (seq-remove #'package-installed-p my/packages)))
  (when missing
    (package-refresh-contents)
    (dolist (pkg missing)
      (package-install pkg))))

;; Keep Custom's auto-writes out of this file.
(setq custom-file (expand-file-name "custom.el" user-emacs-directory))
(when (file-exists-p custom-file)
  (load custom-file))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;; emacsclient server (your $EDITOR points at emacsclient)
(require 'server)
(unless (server-running-p)
  (server-start))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;; Core editing + UI defaults
(setq inhibit-startup-screen t)
(setq-default indent-tabs-mode nil)   ; spaces, not tabs
(setq-default tab-width 4)            ; (replaces the obsolete default-tab-width)
(column-number-mode 1)
(size-indication-mode 1)
(show-paren-mode 1)
(delete-selection-mode 1)
(transient-mark-mode 1)
(when (fboundp 'set-scroll-bar-mode)  ; GUI-only; keeps emacs -nw clean
  (set-scroll-bar-mode 'right))
(setq scroll-step 1)                  ; smooth, place-keeping scroll
(setq visible-bell t)
(setq truncate-partial-width-windows nil)

;; ido + icomplete: makes C-x b and find-file pleasant
(ido-mode 1)
(icomplete-mode 1)

;; window management: C-c <left> undo layout, Shift-arrows to move
(winner-mode 1)
(windmove-default-keybindings)

;; uniquify: path info in buffer names instead of foo<2>
(require 'uniquify)
(setq uniquify-buffer-name-style 'post-forward)

;; colored ls output in shell buffers
(add-hook 'shell-mode-hook #'ansi-color-for-comint-mode-on)

;; let these "dangerous" commands run without nagging
(put 'erase-buffer 'disabled nil)
(put 'narrow-to-region 'disabled nil)

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;; Backups + autosaves: keep #foo# and foo~ out of your working dirs
;;; (modernized replacement for the old temp-files.el; now self-contained
;;;  under ~/.config/emacs/ instead of ~/.emacs_backups etc.)
(let ((backup-dir   (expand-file-name "backups/"   user-emacs-directory))
      (autosave-dir (expand-file-name "autosaves/" user-emacs-directory)))
  (make-directory backup-dir   t)
  (make-directory autosave-dir t)
  (setq backup-directory-alist         `(("." . ,backup-dir)))
  (setq auto-save-file-name-transforms `((".*" ,autosave-dir t))))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;; saveplace: reopen files where you left off
(require 'saveplace)
(setq save-place-file (expand-file-name "saved-places" user-emacs-directory))
(save-place-mode 1)

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;; Keybindings
(global-set-key "\C-c;" 'comment-region)
(global-set-key "\C-c'" 'uncomment-region)
(global-set-key "\C-x\C-a" 'find-file-at-point)
(global-set-key [(control shift ?s)] 'list-matching-lines)
(global-set-key (kbd "C-<tab>")   'next-window-any-frame)
(global-set-key (kbd "C-S-<tab>") 'previous-window-any-frame)

;; Turn off "C-z minimizes Emacs"
(global-unset-key [(control z)])
(global-unset-key [(control x)(control z)])

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;; Whitespace: your ~/.emacs preference -- quiet (do NOT globally show marks),
;;; but always strip trailing whitespace on save.
(require 'whitespace)
(setq whitespace-style
      '(face trailing line space-before-tab newline space-after-tab))
(add-hook 'before-save-hook #'delete-trailing-whitespace)

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;; Hide passwords in shell/comint, and stop shells echoing commands
(defun my-comint-init ()
  (setq comint-process-echoes t))
(add-hook 'comint-mode-hook #'my-comint-init)
(add-hook 'comint-output-filter-functions #'comint-watch-for-password-prompt)

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;; Appearance: font, transparency, initial frame geometry
;;; (only in a GUI frame; keeps -nw and --batch clean)
(when (display-graphic-p)
  ;; 14pt default font (height is in 1/10 pt)
  (set-face-attribute 'default nil :height 140)
  ;; start semi-transparent (active . inactive)
  (add-to-list 'default-frame-alist '(alpha 85 80))
  ;; open at ~half screen width, near-full height
  (add-to-list 'default-frame-alist
               (cons 'width  (- (/ (/ (display-pixel-width) (frame-char-width)) 2) 4)))
  (add-to-list 'default-frame-alist
               (cons 'height (- (/ (display-pixel-height) (frame-char-height)) 7))))

(defun toggle-transparency ()
  "Toggle the current frame between mostly-opaque and semi-transparent."
  (interactive)
  (if (/= (cadr (frame-parameter nil 'alpha)) 100)
      (set-frame-parameter nil 'alpha '(95 100))
    (set-frame-parameter nil 'alpha '(85 80))))
(global-set-key (kbd "C-c t") 'toggle-transparency)

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;; Color theme: fresh built-in dark theme (replaces the vendored hober theme)
(load-theme 'modus-vivendi t)

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;; Bar cursor (I don't like the box cursor)
(when (require 'bar-cursor nil t)   ; soft: won't brick init if the pkg is absent
  (bar-cursor-mode 1))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;; dired
(with-eval-after-load 'dired
  (require 'dired-x))
(setq dired-omit-files-p t)

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;; Git (Magit): C-x g opens the status buffer (staged/unstaged/untracked, diffs,
;;; staging, commit, log, blame). magit-status autoloads, so Magit loads on first use.
(global-set-key (kbd "C-x g") 'magit-status)

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;; diff-hl: live per-line git change markers in the fringe (added/changed/removed),
;;; updated as you type. Falls back to the margin in a terminal (no fringe), and
;;; refreshes in step with Magit stage/unstage/commit so the two stay in sync.
(when (require 'diff-hl nil t)
  (global-diff-hl-mode 1)
  (diff-hl-flydiff-mode 1)                     ; update while editing, not just on save
  (unless (display-graphic-p)
    (diff-hl-margin-mode 1))                   ; terminal fallback: marks in the margin
  (with-eval-after-load 'magit
    (add-hook 'magit-pre-refresh-hook  #'diff-hl-magit-pre-refresh)
    (add-hook 'magit-post-refresh-hook #'diff-hl-magit-post-refresh)))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;; Text utilities

;; compact-uncompact-block: toggle hard line-wrapping on a paragraph/region.
(defun compact-uncompact-block ()
  "Remove or add line ending chars on current paragraph.
This command is similar to a toggle of `fill-paragraph'.
When there is a text selection, act on the region."
  (interactive)
  (let (currentStateIsCompact (bigFillColumnVal 90002000) (deactivate-mark nil))
    (save-excursion
      (setq currentStateIsCompact
            (if (eq last-command this-command)
                (get this-command 'stateIsCompact-p)
              (if (> (- (line-end-position) (line-beginning-position)) fill-column) t nil)))
      (if (region-active-p)
          (if currentStateIsCompact
              (fill-region (region-beginning) (region-end))
            (let ((fill-column bigFillColumnVal))
              (fill-region (region-beginning) (region-end))))
        (if currentStateIsCompact
            (fill-paragraph nil)
          (let ((fill-column bigFillColumnVal))
            (fill-paragraph nil))))
      (put this-command 'stateIsCompact-p (if currentStateIsCompact nil t)))))

;; remove-outer-expression: with point on the opening paren of (foo (bar baz)),
;; C-x C-l unwraps it to (bar baz).
(fset 'remove-outer-expression
      [?\C-\M-k right C-M-left ?\C-y ?\C-\M-k])
(global-set-key "\C-x\C-l" 'remove-outer-expression)

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;; Window-layout macros
;;; C-c 3 -> three columns   C-c 2 -> two-columns-then-split   C-c 1 -> two panes
(fset 'three-column-disp
      [?\C-x ?1 ?\C-x ?3 ?\C-x ?3 ?\M-x ?b ?a ?l ?a tab return ?\C-x ?2 ?\C-x ?o ?\C-x ?o ?\C-x ?o ?\C-x ?2])
(fset 'two-one-one
      [?\C-x ?1 ?\C-x ?3 ?\C-x ?3 ?\M-x ?b ?a ?l ?a ?n ?c ?e ?- tab return ?\C-x ?2])
(fset 'two-one
      "\C-x1\C-x3\C-x2")
(global-set-key (kbd "C-c 3") 'three-column-disp)
(global-set-key (kbd "C-c 2") 'two-one-one)
(global-set-key (kbd "C-c 1") 'two-one)
(put 'three-column-disp 'kmacro t)
(put 'two-one-one 'kmacro t)
(put 'two-one 'kmacro t)

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;; Editor identity reminders  (try ESC : wq <RET>)
(setq w   "This is not vi, you klutz!")
(setq q   "vi is THAT OTHER editor, not THIS ONE.")
(setq w!  "This is not vi!  Don't do that!")
(setq q!  "That command would be great if you were in vi.")
(setq wq  "This is not vi, dumbass!")
(setq wq! "This is EMACS you sleepyhead, not vi!")

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;; Language modes

;; Markdown
(add-to-list 'auto-mode-alist '("\\.md\\'" . gfm-mode))
(add-hook 'gfm-mode-hook #'turn-on-auto-fill)

;; YAML
(add-to-list 'auto-mode-alist '("\\.ya?ml\\'" . yaml-mode))

;; Graphviz / dot
;;   NOTE: updated the dot path from the old Intel Homebrew location
;;   (/usr/local/bin) to Apple Silicon (/opt/homebrew/bin).
(with-eval-after-load 'graphviz-dot-mode
  (setq graphviz-dot-dot-program "/opt/homebrew/bin/dot")
  (setq graphviz-dot-view-command "open -a /Applications/Graphviz.app %s"))

;; Clojure + CIDER
(with-eval-after-load 'clojure-mode
  ;; Compojure route-form indentation
  (define-clojure-indent
    (defroutes 'defun)
    (GET 2) (POST 2) (PUT 2) (DELETE 2) (HEAD 2) (ANY 2) (context 2)))

;; SQL: nicer indentation + readable interactive buffer names
(with-eval-after-load 'sql
  (require 'sql-indent nil t)
  (add-hook 'sql-interactive-mode-hook
            (lambda ()
              (rename-buffer (concat "*SQL:" sql-user "@" sql-database "*")))))

;; Tidbyt: treat Starlark (.star) as Python
(add-to-list 'auto-mode-alist '("\\.star\\'" . python-mode))

;;; init.el ends here
