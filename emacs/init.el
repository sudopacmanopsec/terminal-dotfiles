;;; -*- lexical-binding: t; -*-

;;; Package setup

(require 'package)

(setq package-archives
      '(("gnu"   . "https://elpa.gnu.org/packages/")
        ("nongnu" . "https://elpa.nongnu.org/nongnu/")
        ("melpa" . "https://melpa.org/packages/")))

(package-initialize)

(unless (package-installed-p 'use-package)
  (package-refresh-contents)
  (package-install 'use-package))

(require 'use-package)
(setq use-package-always-ensure t)

;;; Basic settings

(setq inhibit-startup-screen t
      ring-bell-function 'ignore
      make-backup-files t
      backup-directory-alist `(("." . ,(expand-file-name "backups/" user-emacs-directory)))
      auto-save-file-name-transforms `((".*" ,(expand-file-name "auto-save/" user-emacs-directory) t))
      create-lockfiles nil
      use-dialog-box nil
      confirm-kill-emacs nil
      sentence-end-double-space nil
      tab-width 4
      indent-tabs-mode nil
      require-final-newline t
      xref-search-program 'ripgrep)

(make-directory (expand-file-name "backups/" user-emacs-directory) t)
(make-directory (expand-file-name "auto-save/" user-emacs-directory) t)

(menu-bar-mode -1)
(tool-bar-mode -1)
(scroll-bar-mode -1)
(global-auto-revert-mode 1)
(save-place-mode 1)
(recentf-mode 1)
(delete-selection-mode 1)
(electric-pair-mode 1)
(show-paren-mode 1)
(column-number-mode 1)
(global-hl-line-mode 1)
(setq-default indicate-empty-lines t)

;;; Custom file

(setq custom-file (expand-file-name "custom.el" user-emacs-directory))
(load custom-file 'noerror)

;;; Font

(defconst my/default-font "Iosevka Nerd Font Propo")
(defconst my/default-font-height 120)

(defun my/set-frame-font (frame)
  "Set the preferred font on FRAME."
  (with-selected-frame frame
    (set-face-attribute 'default frame
                        :family my/default-font
                        :height my/default-font-height)
    (set-face-attribute 'fixed-pitch frame
                        :family my/default-font
                        :height my/default-font-height)
    (set-face-attribute 'variable-pitch frame
                        :family my/default-font
                        :height my/default-font-height)))

(add-to-list 'default-frame-alist
             `(font . ,(format "%s-%d" my/default-font (/ my/default-font-height 10))))
(add-hook 'after-make-frame-functions #'my/set-frame-font)
(my/set-frame-font (selected-frame))

;; padding

(defun haadi/set-buffer-padding ()
  (dolist (window (window-list))
    (set-window-margins window 3 3)))

(add-hook 'window-configuration-change-hook
          #'haadi/set-buffer-padding)

(add-hook 'after-init-hook
          #'haadi/set-buffer-padding)

;; --------------------------------------------------
;; Vim-style empty-line tildes
;; --------------------------------------------------

(require 'vi-tilde-fringe)
(global-vi-tilde-fringe-mode 1)

;;; Tokyo Night theme

(use-package tokyo-night
  :ensure t
  :config
  (load-theme 'tokyo-night t))

;;; Completion

(use-package vertico
  :init
  (vertico-mode 1))

(use-package orderless
  :custom
  (completion-styles '(orderless basic))
  (completion-category-overrides
   '((file (styles basic partial-completion)))))

(use-package marginalia
  :init
  (marginalia-mode 1))

(use-package consult
  :bind (("C-s"   . consult-line)
         ("C-x b" . consult-buffer)
         ("M-g g" . consult-goto-line)
         ("M-s r" . consult-ripgrep)
         ("M-s f" . consult-find)))

(use-package corfu
  :custom
  (corfu-auto t)
  (corfu-auto-delay 0.15)
  (corfu-auto-prefix 2)
  (corfu-cycle t)
  :init
  (global-corfu-mode 1))

;;; Tree-sitter
;;
;; Install grammars with M-x treesit-install-language-grammar.
;; Do this before relying on the corresponding *-ts-mode remaps below.

(use-package treesit
  :ensure nil
  :config
  (setq treesit-language-source-alist
        '((bash "https://github.com/tree-sitter/tree-sitter-bash")
          (c "https://github.com/tree-sitter/tree-sitter-c")
          (cpp "https://github.com/tree-sitter/tree-sitter-cpp")
          (css "https://github.com/tree-sitter/tree-sitter-css")
          (go "https://github.com/tree-sitter/tree-sitter-go")
          (gomod "https://github.com/camdencheek/tree-sitter-go-mod")
          (html "https://github.com/tree-sitter/tree-sitter-html")
          (javascript "https://github.com/tree-sitter/tree-sitter-javascript")
          (json "https://github.com/tree-sitter/tree-sitter-json")
          (lua "https://github.com/tree-sitter-grammars/tree-sitter-lua")
          (make "https://github.com/tree-sitter-grammars/tree-sitter-make")
          (markdown "https://github.com/tree-sitter-grammars/tree-sitter-markdown")
          (python "https://github.com/tree-sitter/tree-sitter-python")
          (rust "https://github.com/tree-sitter/tree-sitter-rust")
          (toml "https://github.com/tree-sitter/tree-sitter-toml")
          (tsx "https://github.com/tree-sitter/tree-sitter-typescript" "master" "tsx/src")
          (typescript "https://github.com/tree-sitter/tree-sitter-typescript" "master" "typescript/src")
          (yaml "https://github.com/tree-sitter-grammars/tree-sitter-yaml")))

  (setq major-mode-remap-alist
        '((python-mode . python-ts-mode)
          (c-mode . c-ts-mode)
          (c++-mode . c++-ts-mode)
          (js-mode . js-ts-mode)
          (typescript-mode . typescript-ts-mode)
          (go-mode . go-ts-mode)
          (rust-mode . rust-ts-mode)
          (css-mode . css-ts-mode)
          (json-mode . json-ts-mode)
          (sh-mode . bash-ts-mode))))

;;; LSP

(use-package lsp-mode
  :commands (lsp lsp-deferred)
  :init
  (setq lsp-keymap-prefix "C-c l"
        lsp-auto-guess-root t
        lsp-enable-symbol-highlighting t
        lsp-enable-on-type-formatting nil
        lsp-headerline-breadcrumb-enable t
        lsp-idle-delay 0.5
        lsp-prefer-flymake nil
        lsp-clients-clangd-args
        '("--background-index"
          "--clang-tidy"
          "--completion-style=detailed"
          "--header-insertion=iwyu"))
  :hook ((python-mode . lsp-deferred)
         (python-ts-mode . lsp-deferred)
         (js-mode . lsp-deferred)
         (js-ts-mode . lsp-deferred)
         (typescript-mode . lsp-deferred)
         (typescript-ts-mode . lsp-deferred)
         (c-mode . lsp-deferred)
         (c-ts-mode . lsp-deferred)
         (c++-mode . lsp-deferred)
         (c++-ts-mode . lsp-deferred)
         (rust-mode . lsp-deferred)
         (rust-ts-mode . lsp-deferred)
         (go-mode . lsp-deferred)
         (go-ts-mode . lsp-deferred)
         (lsp-mode . lsp-enable-which-key-integration)))

(use-package lsp-ui
  :commands lsp-ui-mode
  :hook (lsp-mode . lsp-ui-mode)
  :custom
  (lsp-ui-doc-enable t)
  (lsp-ui-doc-position 'at-point)
  (lsp-ui-sideline-enable t)
  (lsp-ui-sideline-show-diagnostics t)
  (lsp-ui-sideline-show-hover t))

;; --------------------------------------------------
;; Hide diagnostics in Evil insert mode
;; --------------------------------------------------

(defun haadi/hide-diagnostics-in-insert ()
  (when (bound-and-true-p evil-local-mode)
    (if (evil-insert-state-p)
        (progn
          (setq-local haadi/diagnostics-were-enabled
                      (bound-and-true-p flymake-mode))
          (when flymake-mode
            (flymake-mode -1)))
      (when (and (boundp 'haadi/diagnostics-were-enabled)
                 haadi/diagnostics-were-enabled)
        (flymake-mode 1)))))

(add-hook 'evil-insert-state-entry-hook
          (lambda ()
            (when (bound-and-true-p flymake-mode)
              (setq haadi/diagnostics-were-enabled t)
              (flymake-mode -1))))

(add-hook 'evil-insert-state-exit-hook
          (lambda ()
            (when (and (boundp 'haadi/diagnostics-were-enabled)
                       haadi/diagnostics-were-enabled)
              (flymake-mode 1))))

;;; Language support

(use-package go-mode
  :mode "\\.go\\'")

;; gofmt-before-save is provided by go-mode. Attach it buffer-locally to both
;; Go major modes after go-mode has been loaded.
(with-eval-after-load 'go-mode
  (defun my/go-format-on-save ()
    (add-hook 'before-save-hook #'gofmt-before-save nil t))
  (add-hook 'go-mode-hook #'my/go-format-on-save)
  (add-hook 'go-ts-mode-hook #'my/go-format-on-save))

(use-package flycheck
  :init
  (global-flycheck-mode 1))

;;; Org and notes

(use-package org
  :ensure nil
  :custom
  (org-directory (expand-file-name "~/notes"))
  (org-startup-indented t)
  (org-hide-emphasis-markers t))

(use-package denote
  :bind (("C-c n n" . denote)
         ("C-c n f" . denote-open-or-create)
         ("C-c n l" . denote-link))
  :custom
  (denote-directory (expand-file-name "~/notes")))

(use-package evil-org
  :after org
  :hook (org-mode . evil-org-mode)
  :config
  (require 'evil-org-agenda)
  (evil-org-agenda-set-keys)
  (evil-org-set-key-theme
   '(navigation insert textobjects additional calendar)))

;;; Terminal, web, and mail

(use-package ghostel
  :bind ("C-c t" . ghostel))

(use-package eww
  :ensure nil
  :custom
  (shr-use-fonts nil)
  :bind ("C-c w" . eww))

(use-package gnus
  :ensure nil
  :custom
  (gnus-select-method '(nnnil ""))
  (gnus-permanently-visible-groups "INBOX")
  (message-send-mail-function 'smtpmail-send-it))

;;; Evil

(use-package evil
  :init
  (setq evil-want-integration t
        evil-want-keybinding nil
        evil-undo-system 'undo-redo)
  :config
  (evil-mode 1))

(use-package evil-collection
  :after evil
  :config
  (evil-collection-init))

;;; Quality of life

(use-package which-key
  :init
  (which-key-mode 1))

(use-package vundo)

(use-package magit)

(use-package diff-hl
  :hook ((prog-mode . diff-hl-mode)
         (dired-mode . diff-hl-dired-mode))
  :init
  (global-diff-hl-mode 1))

(use-package colorful-mode
  :hook (prog-mode . colorful-mode))

(use-package indent-bars
  :hook (prog-mode . indent-bars-mode))

(use-package doom-modeline
  :init
  (doom-modeline-mode 1))

;;; Helper functions

(defun my/move-line-down ()
  "Move the current line down by one."
  (interactive)
  (let ((column (current-column)))
    (forward-line 1)
    (transpose-lines 1)
    (forward-line -1)
    (move-to-column column)))

(defun my/move-line-up ()
  "Move the current line up by one."
  (interactive)
  (let ((column (current-column)))
    (transpose-lines 1)
    (forward-line -2)
    (move-to-column column)))

(defun my/chmod-plus-x ()
  "Make the current file executable."
  (interactive)
  (unless buffer-file-name
    (user-error "This buffer is not visiting a file"))
  (let ((file buffer-file-name))
    (set-file-modes file #o755)
    (message "Made %s executable" file)))

(defun my/php-cs-fixer ()
  "Run php-cs-fixer on the current file."
  (interactive)
  (unless buffer-file-name
    (user-error "This buffer is not visiting a file"))
  (unless (executable-find "php-cs-fixer")
    (user-error "php-cs-fixer is not installed or not on PATH"))
  (let ((file buffer-file-name))
    (shell-command
     (format "php-cs-fixer fix %s --using-cache=no"
             (shell-quote-argument file)))
    (revert-buffer :ignore-auto :noconfirm)))

(defun my/reload-init-file ()
  "Reload the Emacs init file."
  (interactive)
  (load-file user-init-file))

(defun my/center-after-evil-search (&rest _)
  "Center the screen after an Evil search."
  (evil-scroll-line-to-center nil))

(with-eval-after-load 'evil
  (advice-add 'evil-search-next :after #'my/center-after-evil-search)
  (advice-add 'evil-search-previous :after #'my/center-after-evil-search))

;;; Keybindings

(use-package general
  :after evil
  :config
  (general-evil-setup t)

  ;; Normal state
  (general-define-key
   :states 'normal
   "Q" #'ignore
   "C-d" (lambda () (interactive)
           (evil-scroll-down nil)
           (evil-scroll-line-to-center nil))
   "C-u" (lambda () (interactive)
           (evil-scroll-up nil)
           (evil-scroll-line-to-center nil))
   "C-j" (lambda () (interactive)
           (next-error)
           (evil-scroll-line-to-center nil))
   "C-k" (lambda () (interactive)
           (previous-error)
           (evil-scroll-line-to-center nil)))

  ;; Visual state
  (general-define-key
   :states 'visual
   "J" #'my/move-line-down
   "K" #'my/move-line-up)

  ;; Insert state
  (general-define-key
   :states 'insert
   "C-c" #'evil-normal-state
   "C-h" #'backward-char
   "C-j" #'next-line
   "C-k" #'previous-line
   "C-l" #'forward-char
   "C-w" #'evil-forward-word-begin
   "C-e" #'evil-forward-word-end
   "C-b" #'evil-backward-word-begin
   "C-S-w" #'evil-forward-WORD-begin
   "C-S-e" #'evil-forward-WORD-end
   "C-S-b" #'evil-backward-WORD-begin)

  ;; Space leader
  (general-create-definer my/leader
    :states '(normal visual motion)
    :keymaps 'override
    :prefix "SPC")

  (my/leader
    "SPC" '(execute-extended-command :which-key "M-x")
    "e"   '(eval-buffer :which-key "Evaluate buffer")
    "cd"  '(dired-jump :which-key "File explorer")
    ":"   '(execute-extended-command :which-key "M-x")
    "o"   '(vundo :which-key "Undo tree")
    "x"   '(my/chmod-plus-x :which-key "chmod +x")
    "cc"  '(my/php-cs-fixer :which-key "PHP CS Fixer")
    "rl"  '(my/reload-init-file :which-key "Reload init.el")
    "s"   '(evil-ex-substitute :which-key "Substitute")

    ;; Delete/paste without overwriting the default register.
    "d"   '((lambda (beg end)
              (interactive "r")
              (evil-delete beg end nil ?_))
            :which-key "Delete to black hole")
    "p"   '((lambda (beg end)
              (interactive "r")
              (evil-delete beg end nil ?_)
              (evil-paste-before 1))
            :which-key "Replace to black hole")

    ;; Org
    ","   '(:ignore t :which-key "Org")
    ",a"  '(org-agenda :which-key "Agenda")
    ",c"  '(org-capture :which-key "Capture")
    ",t"  '(org-todo :which-key "Toggle TODO")
    ",s"  '(org-schedule :which-key "Schedule")
    ",d"  '(org-deadline :which-key "Deadline")

    ;; Compile and errors
    "m"   '(:ignore t :which-key "Make / compile")
    "mm"  '(compile :which-key "Compile")
    "c"   '(:ignore t :which-key "Errors")
    "co"  '(compilation-display-error :which-key "Show compilation error")
    "cl"  '(delete-other-windows :which-key "Close other windows")
    "cn"  '(next-error :which-key "Next error")
    "cp"  '(previous-error :which-key "Previous error")

    ;; LSP
    "l"   '(:ignore t :which-key "LSP")
    "li"  '(lsp-describe-session :which-key "LSP session")
    "lr"  '(lsp-rename :which-key "Rename")
    "la"  '(lsp-execute-code-action :which-key "Code action")
    "lf"  '(lsp-format-buffer :which-key "Format buffer")
    "ld"  '(lsp-find-definition :which-key "Definition")
    "lD"  '(lsp-find-references :which-key "References")
    "lh"  '(lsp-describe-thing-at-point :which-key "Documentation")
    "ls"  '(lsp-workspace-restart :which-key "Restart workspace")
    "le"  '(flycheck-list-errors :which-key "Diagnostics")
    "lo"  '(lsp-organize-imports :which-key "Organize imports")
    "lt"  '(lsp-goto-type-definition :which-key "Type definition")

    ;; Git, files, notes, terminal, web
    "g"   '(:ignore t :which-key "Git")
    "gg"  '(magit-status :which-key "Magit")
    "f"   '(:ignore t :which-key "Find")
    "ff"  '(find-file :which-key "Find file")
    "fg"  '(consult-ripgrep :which-key "Search project")
    "fb"  '(consult-buffer :which-key "Switch buffer")
    "n"   '(:ignore t :which-key "Notes")
    "nf"  '(denote-open-or-create :which-key "Find/create note")
    "nn"  '(denote :which-key "New note")
    "t"   '(ghostel :which-key "Terminal")
    "w"   '(eww :which-key "Web browser")))

(provide 'init)
;;; init.el ends here
