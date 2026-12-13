;;; -*- lexical-binding: t -*-

(require 'package)
(add-to-list 'package-archives '("melpa" . "https://melpa.org/packages/") t)
(package-initialize)

;; Refresh package list automatically if not cached yet
(unless package-archive-contents
  (package-refresh-contents))

;; Keep UI customizations separate so they don't clutter init.el
(setq custom-file (expand-file-name "custom.el" user-emacs-directory))
(load custom-file 'noerror)

;; Theme (auto-installs if missing)
(use-package tokyo-night
  :ensure t
  :config
  (load-theme 'tokyo-night t))

;; Remove top bars and scrollbars
(menu-bar-mode -1)
(tool-bar-mode -1)
(scroll-bar-mode -1)

;; Skip the startup splash screen and open straight to an empty scratch buffer
(setq inhibit-startup-screen t)

;; Force Iosevka Nerd Font Propo 12pt everywhere
(set-face-attribute 'default nil :family "Iosevka Nerd Font Propo" :height 120)
(set-face-attribute 'fixed-pitch nil :family "Iosevka Nerd Font Propo" :height 120)
(set-face-attribute 'variable-pitch nil :family "Iosevka Nerd Font Propo" :height 120)

;; Ensure all new Emacs frames/windows also inherit the exact font
(add-to-list 'default-frame-alist '(font . "Iosevka Nerd Font Propo-12"))

;; Autocomplete popup (Corfu)
(use-package corfu
  :ensure t
  :custom
  (corfu-auto t)                 ; Show completions automatically while typing
  (corfu-auto-delay 0.1)         ; Fast popup delay
  (corfu-auto-prefix 2)          ; Trigger after 2 characters
  :init
  (global-corfu-mode))

;; Built-in LSP (Eglot)
(use-package eglot
  :ensure nil                    ; Built into Emacs 29+
  :hook ((python-mode . eglot-ensure)
         (js-mode . eglot-ensure)
         (typescript-mode . eglot-ensure)
         (c-mode . eglot-ensure)
         (c++-mode . eglot-ensure)
         (rust-mode . eglot-ensure)))

;; Fast finding & fuzzy search (Vertico + Orderless + Consult + Ripgrep)
(use-package vertico
  :ensure t
  :init
  (vertico-mode))

(use-package orderless
  :ensure t
  :custom
  (completion-styles '(orderless basic))
  (completion-category-overrides '((file (styles basic partial-completion)))))

(use-package consult
  :ensure t
  :bind (("C-s"   . consult-line)        ; Fuzzy search in current file
         ("C-x b" . consult-buffer)      ; Fast buffer/file switcher
         ("M-g g" . consult-goto-line)   ; Jump to line
         ("M-s r" . consult-ripgrep)     ; Live ripgrep search across project
         ("M-s f" . consult-find)))      ; Fast file finder

(setq xref-search-program 'ripgrep)

;; Terminal emulator (Ghostel)
(use-package ghostel
  :ensure t
  :bind ("C-c t" . ghostel))

;; Note taking (Org + Denote)
(use-package org
  :ensure nil
  :custom
  (org-directory "~/notes")
  (org-startup-indented t)
  (org-hide-emphasis-markers t))

(use-package denote
  :ensure t
  :custom
  (denote-directory (expand-file-name "~/notes"))
  :bind (("C-c n n" . denote)                ; Create a new note
         ("C-c n f" . denote-open-or-create) ; Find or create a note
         ("C-c n l" . denote-link)))         ; Link to another note

;; Web browsing (Built-in EWW)
(use-package eww
  :ensure nil
  :custom
  (shr-use-fonts nil)                    ; Keep Iosevka 12pt font on webpages
  :bind ("C-c w" . eww))

;; Email (Built-in Gnus)
(use-package gnus
  :ensure nil
  :custom
  (gnus-select-method '(nnnil ""))
  (gnus-permanently-visible-groups "INBOX")
  (message-send-mail-function 'smtpmail-send-it))

;; Vim keybindings (Evil)
(use-package evil
  :ensure t
  :init
  (setq evil-want-integration t)
  (setq evil-want-keybinding nil) ; Required for evil-collection
  :config
  (evil-mode 1))

;; Vim bindings across the rest of Emacs (Dired, Gnus, EWW, etc.)
(use-package evil-collection
  :after evil
  :ensure t
  :config
  (evil-collection-init))

;; Make Evil play nicely with Org-mode headings, tables, and agendas
(use-package evil-org
  :ensure t
  :after org
  :hook (org-mode . evil-org-mode)
  :config
  (require 'evil-org-agenda)
  (evil-org-agenda-set-keys))

;; ============================================================================
;; NEOVIM PLUGIN EQUIVALENTS & QUALITY OF LIFE
;; ============================================================================

;; Built-in which-key popup (Emacs 30+)
(use-package which-key
  :ensure nil
  :init (which-key-mode))

;; Visual undo tree (replaces mbbill/undotree)
(use-package vundo
  :ensure t)

;; Git client (replaces vim-fugitive) & gutter signs (replaces gitsigns.nvim)
(use-package magit
  :ensure t)

(use-package diff-hl
  :ensure t
  :init (global-diff-hl-mode))

;; Highlight hex colors inline (replaces nvim-highlight-colors)
(use-package colorful-mode
  :ensure t
  :hook (prog-mode css-mode))

;; Indent guides (replaces indent-blankline.nvim)
(use-package indent-bars
  :ensure t
  :hook (prog-mode . indent-bars-mode))

;; Clean statusline (replaces lualine.nvim)
(use-package doom-modeline
  :ensure t
  :init (doom-modeline-mode 1))

;; ============================================================================
;; EXACT NEOVIM KEYBINDINGS PORT (via general.el)
;; ============================================================================

;; Helper functions to match your exact Vim macros
(defun my/move-line-down ()
  (interactive)
  (let ((col (current-column)))
    (save-excursion (forward-line) (transpose-lines 1))
    (forward-line) (move-to-column col)))

(defun my/move-line-up ()
  (interactive)
  (let ((col (current-column)))
    (transpose-lines 1) (forward-line -2) (move-to-column col)))

(defun my/chmod-plus-x ()
  (interactive)
  (shell-command (concat "chmod +x " (shell-quote-argument (buffer-file-name))))
  (message "Made %s executable" (buffer-file-name)))

(defun my/php-cs-fixer ()
  (interactive)
  (shell-command (concat "php-cs-fixer fix " (shell-quote-argument (buffer-file-name)) " --using-cache=no"))
  (revert-buffer t t t))

;; Center screen after jumps/searches (zz / nzzzv)
(advice-add 'evil-search-next :after (lambda (&rest _) (evil-scroll-line-to-center nil)))
(advice-add 'evil-search-previous :after (lambda (&rest _) (evil-scroll-line-to-center nil)))

(use-package general
  :ensure t
  :after evil
  :config
  (general-evil-setup t)

  ;; Non-leader bindings (Normal, Visual, Insert)
  (general-define-key
   :states 'normal
   "Q"     'ignore                                      ; Disable Ex mode
   "C-d"   (lambda () (interactive) (evil-scroll-down nil) (evil-scroll-line-to-center nil))
   "C-u"   (lambda () (interactive) (evil-scroll-up nil) (evil-scroll-line-to-center nil))
   "C-j"   (lambda () (interactive) (next-error) (evil-scroll-line-to-center nil))
   "C-k"   (lambda () (interactive) (previous-error) (evil-scroll-line-to-center nil)))

  (general-define-key
   :states 'visual
   "J"     'my/move-line-down                           ; Move selection/line down
   "K"     'my/move-line-up)                            ; Move selection/line up

  (general-define-key
   :states 'insert
   "C-c"   'evil-normal-state                           ; <C-c> as <Esc>
   "C-h"   'left-char                                   ; Insert mode arrows
   "C-j"   'next-line
   "C-k"   'previous-line
   "C-l"   'right-char
   "C-w"   'evil-forward-word-begin                     ; Insert mode word jumps
   "C-e"   'evil-forward-word-end
   "C-b"   'evil-backward-word-begin
   "C-S-w" 'evil-forward-WORD-begin
   "C-S-e" 'evil-forward-WORD-end
   "C-S-b" 'evil-backward-WORD-begin)

  ;; Spacebar Leader Keybindings (<leader> = SPC)
  (general-create-definer my/leader
    :states '(normal visual motion)
    :keymaps 'override
    :prefix "SPC")

  (my/leader
    "SPC" '(eval-buffer :which-key "Source current file")
    "cd"  '(dired-jump :which-key "File explorer (Oil/Ex)")
    ":"   '(execute-extended-command :which-key "M-x")
    "o"   '(vundo :which-key "Undotree")
    "x"   '(my/chmod-plus-x :which-key "chmod +x")
    "cc"  '(my/php-cs-fixer :which-key "PHP CS Fixer")
    "rl"  '((lambda () (interactive) (load-file "~/.emacs.d/init.el")) :which-key "Reload init.el")
    "s"   '(evil-ex-substitute :which-key "Substitute")

    ;; Black-hole delete/paste (<leader>d and <leader>p)
    "d"   '((lambda (beg end) (interactive "r") (evil-delete beg end nil ?_)) :which-key "Delete to void")
    "p"   '((lambda (beg end) (interactive "r") (evil-delete beg end nil ?_) (evil-paste-before 1)) :which-key "Paste over void")

    ;; Compile & Quickfix (<leader>mm, co, cl, cn, cp)
    "m"   '(:ignore t :which-key "Make/Compile")
    "mm"  '(compile :which-key "Run make / compile")
    "c"   '(:ignore t :which-key "Quickfix / Code")
    "co"  '(compilation-display-error :which-key "Open compilation/quickfix")
    "cl"  '(delete-other-windows :which-key "Close quickfix window")
    "cn"  '(next-error :which-key "Next error")
    "cp"  '(previous-error :which-key "Prev error")

    ;; LSP Info (<leader>li)
    "l"   '(:ignore t :which-key "LSP")
    "li"  '(eglot-events-buffer :which-key "LSP Info / Events")
    "lr"  '(eglot-rename :which-key "Rename symbol")
    "la"  '(eglot-code-actions :which-key "Code actions")

    ;; Git, Notes, Terminal, Search & Web extras
    "g"   '(:ignore t :which-key "Git")
    "gg"  '(magit-status :which-key "Magit status")
    "f"   '(:ignore t :which-key "Find")
    "ff"  '(consult-find :which-key "Find file")
    "fg"  '(consult-ripgrep :which-key "Live ripgrep")
    "fb"  '(consult-buffer :which-key "Switch buffer")
    "n"   '(:ignore t :which-key "Notes")
    "nf"  '(denote-open-or-create :which-key "Find/Create note")
    "nn"  '(denote :which-key "New note")
    "t"   '(ghostel :which-key "Terminal (Ghostel)")
    "w"   '(eww :which-key "Web browser (EWW)")))

