;;; -*- lexical-binding: t; -*-

(require 'package)

(setopt package-archives
        '(("nongnu" . "https://elpa.nongnu.org/nongnu/")
          ("gnu"    . "https://elpa.gnu.org/packages/")
          ("melpa"  . "https://melpa.org/packages/")))

(setopt package-archive-priorities
        '(("nongnu" . 10)
          ("gnu"    . 5)
          ("melpa"  . 0)))

(require 'use-package)
(setopt use-package-always-ensure t)

(setopt custom-file (locate-user-emacs-file "custom.el"))
(when (file-exists-p custom-file)
  (load custom-file))

(use-package emacs
  :ensure nil
  :custom
  (inhibit-startup-screen t)
  (initial-scratch-message "")
  (ring-bell-function #'ignore)
  (backup-directory-alist
   `(("." . ,(locate-user-emacs-file "backup/"))))
  (backup-by-copying t)
  (version-control t)
  (delete-old-versions t)
  (auto-save-file-name-transforms
   `((".*" ,(locate-user-emacs-file "auto-save/") t)))
  (create-lockfiles nil)
  (use-short-answers t)
  (indent-tabs-mode nil)
  (tab-width 4)
  (require-final-newline t)
  (history-length 1000)
  (recentf-max-saved-items 200)
  (completion-ignore-case t)
  (read-file-name-completion-ignore-case t)
  (read-buffer-completion-ignore-case t)
  (enable-recursive-minibuffers t)
  (scroll-conservatively 101)
  :config
  (make-directory (locate-user-emacs-file "auto-save/") t)
  (set-language-environment "Japanese")
  (setopt cjk-ambiguous-chars-are-wide nil)
  (prefer-coding-system 'utf-8)
  (global-auto-revert-mode 1)
  (savehist-mode 1)
  (save-place-mode 1)
  (recentf-mode 1)
  (column-number-mode 1)
  (pixel-scroll-precision-mode 1)
  (electric-pair-mode 1)
  (delete-selection-mode 1)
  (editorconfig-mode 1)
  (repeat-mode 1)
  (unless (display-graphic-p)
    (xterm-mouse-mode 1)))

(when (eq system-type 'darwin)
  (setopt mac-command-modifier 'meta))

(use-package exec-path-from-shell
  :if (and (eq system-type 'darwin) (display-graphic-p))
  :config
  (exec-path-from-shell-initialize))

(add-hook 'prog-mode-hook #'display-line-numbers-mode)

(when (display-graphic-p)
  (cl-flet ((first-font (families)
              (seq-find (lambda (f) (member f (font-family-list))) families)))
    (when-let* ((font (first-font '("UDEV Gothic 35NF" "Noto Sans Mono CJK JP" "Menlo"))))
      (set-face-attribute 'default nil :family font :height 160))
    (when-let* ((ja-font (first-font '("UDEV Gothic 35NF" "Noto Sans Mono CJK JP"))))
      (dolist (charset '(japanese-jisx0208 han kana cjk-misc))
        (set-fontset-font t charset (font-spec :family ja-font))))))

(use-package doom-themes
  :custom
  (doom-themes-enable-bold t)
  (doom-themes-enable-italic t)
  :config
  (load-theme 'doom-dracula t)
  (custom-theme-set-faces
   'doom-dracula
   `(corfu-border ((t :background ,(doom-color 'base4))))
   `(corfu-bar    ((t :background ,(doom-color 'comments))))
   `(tab-bar
     ((t :background ,(doom-color 'bg-alt) :foreground ,(doom-color 'comments)
         :box nil :inherit unspecified)))
   `(tab-bar-tab
     ((t :background ,(doom-color 'violet) :foreground ,(doom-color 'bg) :weight bold
         :box (:line-width (1 . 4) :style flat-button) :inherit unspecified)))
   `(tab-bar-tab-inactive
     ((t :background ,(doom-color 'base2) :foreground ,(doom-color 'violet)
         :box (:line-width (1 . 4) :style flat-button) :inherit unspecified))))
  (enable-theme 'doom-dracula)
  (doom-themes-org-config))

(use-package nerd-icons)

(use-package doom-modeline
  :custom
  (doom-modeline-buffer-file-name-style 'truncate-with-project)
  :init
  (doom-modeline-mode 1))

(use-package tab-bar
  :ensure nil
  :custom
  (tab-bar-show t)
  (tab-bar-format '(tab-bar-format-tabs tab-bar-separator))
  (tab-bar-close-button-show nil)
  (tab-bar-new-button-show nil)
  (tab-bar-separator " ")
  (tab-bar-auto-width nil)
  (tab-bar-tab-name-truncated-max 24)
  (tab-bar-tab-name-function
   (lambda () (buffer-name (window-buffer (get-mru-window nil nil nil t)))))
  (tab-bar-select-tab-modifiers '(meta))
  (tab-bar-tab-hints t)
  (tab-bar-tab-name-format-functions
   '(tab-bar-tab-name-format-truncated
     tab-bar-tab-name-format-hints
     (lambda (name _tab _i) (concat " " name " "))
     tab-bar-tab-name-format-close-button
     tab-bar-tab-name-format-face
     tab-bar-tab-name-format-mouse-face))
  :config
  (tab-bar-mode 1))

(use-package vertico
  :custom
  (vertico-count 10)
  (vertico-cycle t)
  (vertico-count-format '("%-8s " . "%s/%s"))
  :init
  (vertico-mode 1))

(use-package vertico-directory
  :ensure nil
  :after vertico
  :bind (:map vertico-map
              ("RET"   . vertico-directory-enter)
              ("DEL"   . vertico-directory-delete-char)
              ("M-DEL" . vertico-directory-delete-word)
              ("/"     . my/vertico-directory-slash))
  :hook (rfn-eshadow-update-overlay . vertico-directory-tidy)
  :config
  (defun my/vertico-directory-slash ()
    (interactive)
    (if-let* (((>= vertico--index 0))
              ((eq 'file (vertico--metadata-get 'category)))
              (cand (vertico--candidate))
              ((string-suffix-p "/" cand))
              ((not (equal (minibuffer-contents-no-properties) cand))))
        (vertico-insert)
      (call-interactively #'self-insert-command))))

(use-package orderless
  :custom
  (completion-styles '(orderless basic))
  (completion-category-overrides '((file (styles basic partial-completion)))))

(use-package marginalia
  :bind (:map minibuffer-local-map
              ("M-A" . marginalia-cycle))
  :init
  (marginalia-mode 1)
  :config
  (setf (alist-get 'buffer marginalia-annotators)
        '(none marginalia-annotate-buffer)
        (alist-get 'project-buffer marginalia-annotators)
        '(none marginalia-annotate-buffer)))

(use-package nerd-icons-completion
  :after marginalia
  :hook (marginalia-mode . nerd-icons-completion-marginalia-setup)
  :config
  (nerd-icons-completion-mode 1))

(use-package consult
  :bind
  (([remap switch-to-buffer]              . consult-buffer)
   ([remap switch-to-buffer-other-window] . consult-buffer-other-window)
   ([remap switch-to-buffer-other-frame]  . consult-buffer-other-frame)
   ([remap switch-to-buffer-other-tab]    . consult-buffer-other-tab)
   ([remap project-switch-to-buffer]      . consult-project-buffer)
   ([remap yank-pop]                 . consult-yank-pop)
   ([remap goto-line]                . consult-goto-line)
   ([remap imenu]                    . consult-imenu)
   ("M-g f" . consult-flymake)
   ("M-s l" . consult-line)
   ("M-s r" . consult-ripgrep)
   ("M-s f" . consult-fd))
  :custom
  (xref-show-xrefs-function #'consult-xref)
  (xref-show-definitions-function #'consult-xref)
  :config
  (let ((items (plist-get consult-source-recent-file :items)))
    (setq consult-source-recent-file
          (plist-put (copy-sequence consult-source-recent-file) :items
                     (lambda ()
                       (let* ((files (funcall items))
                              (names (mapcar #'file-name-nondirectory files)))
                         (cl-mapcar (lambda (file name)
                                      (cons (if (> (cl-count name names :test #'equal) 1)
                                                file
                                              name)
                                            file))
                                    files names)))))))

(use-package embark
  :bind
  (("C-." . embark-act)
   ("C-;" . embark-dwim)
   ("C-c e" . embark-act)
   ("C-c E" . embark-dwim)
   ([remap describe-bindings] . embark-bindings)))

(use-package embark-consult
  :after (embark consult)
  :hook (embark-collect-mode . consult-preview-at-point-mode))

(use-package corfu
  :custom
  (corfu-auto t)
  (corfu-auto-delay 0.1)
  (corfu-auto-prefix 2)
  (corfu-cycle t)
  :init
  (global-corfu-mode 1)
  (corfu-popupinfo-mode 1))

(use-package cape
  :init
  (add-hook 'completion-at-point-functions #'cape-file)
  (add-hook 'completion-at-point-functions #'cape-dabbrev))

(use-package nerd-icons-corfu
  :after corfu
  :config
  (add-to-list 'corfu-margin-formatters #'nerd-icons-corfu-formatter))

(use-package which-key
  :ensure nil
  :init
  (which-key-mode 1))

(use-package dired
  :ensure nil
  :custom
  (dired-listing-switches "-alh")
  (dired-dwim-target t)
  (dired-kill-when-opening-new-dired-buffer t)
  :config
  (when-let* ((gls (executable-find "gls")))
    (setopt insert-directory-program gls
            dired-listing-switches "-alh --group-directories-first")))

(use-package nerd-icons-dired
  :hook (dired-mode . nerd-icons-dired-mode))

(use-package treemacs
  :bind (("C-c t" . treemacs)
         ("C-c T" . treemacs-select-window))
  :custom
  (treemacs-width 30)
  (treemacs-is-never-other-window t)
  :config
  (treemacs-follow-mode 1)
  (treemacs-project-follow-mode 1)
  (treemacs-filewatch-mode 1)
  (treemacs-git-mode 'simple))

(use-package treemacs-nerd-icons
  :after treemacs
  :config
  (treemacs-nerd-icons-config))

(use-package treemacs-magit :after (treemacs magit))

(use-package treemacs-tab-bar
  :after treemacs
  :config
  (treemacs-set-scope-type 'Tabs))

(use-package magit
  :bind ("C-x g" . magit-status))

(use-package diff-hl
  :hook (magit-post-refresh . diff-hl-magit-post-refresh)
  :init
  (global-diff-hl-mode 1)
  (unless (display-graphic-p)
    (diff-hl-margin-mode 1)))

(use-package treesit
  :ensure nil
  :custom
  (treesit-enabled-modes t)
  (treesit-auto-install-grammar 'always)
  (treesit-font-lock-level 4))

(use-package markdown-ts-mode
  :ensure nil
  :mode "\\.\\(?:md\\|markdown\\)\\'")

(use-package go-ts-mode
  :ensure nil
  ;; gofmt indents with one tab per level, so match the offset to tab-width.
  ;; The default of 8 inserts two tabs per level when tab-width is 4.
  :custom
  (go-ts-mode-indent-offset 4))

(use-package js
  :ensure nil
  :mode ("\\.[cm]js\\'" . js-ts-mode))

(use-package jsonnet-ts-mode
  :vc (:url "https://github.com/takahisa/jsonnet-ts-mode" :rev :newest)
  ;; jsonnet-language-server 0.18.0 sends signatureHelpProvider, but it does
  ;; not support signature help. Eglot asks for it when the cursor stops, and
  ;; the server returns an error. So we turn it off in Jsonnet buffers.
  ;; https://github.com/grafana/jsonnet-language-server/issues/306
  :hook (jsonnet-ts-mode . (lambda ()
                             (setq-local eglot-ignored-server-capabilities
                                         (cons :signatureHelpProvider
                                               eglot-ignored-server-capabilities))))
  :defer t
  :config
  (unless (treesit-language-available-p 'jsonnet)
    (jsonnet-ts-mode-install-grammar)))

(use-package eglot
  :ensure nil
  :hook ((yaml-ts-mode
          json-ts-mode toml-ts-mode
          go-ts-mode go-mod-ts-mode
          js-ts-mode typescript-ts-mode tsx-ts-mode
          mhtml-ts-mode python-ts-mode ruby-ts-mode bash-ts-mode
          jsonnet-ts-mode rust-ts-mode) . eglot-ensure)
  :custom
  (eglot-autoshutdown t)
  (eglot-events-buffer-config '(:size 0))
  ;; Semantic tokens from the server repaint what tree-sitter colors, and
  ;; Eglot maps them to faces coarsely (e.g. package names get the keyword
  ;; face). Keep tree-sitter highlighting only.
  (eglot-ignored-server-capabilities '(:semanticTokensProvider))
  :bind (:map eglot-mode-map
              ("C-c l r" . eglot-rename)
              ("C-c l a" . eglot-code-actions)
              ("C-c l f" . eglot-format-buffer)
              ("C-c l t" . eglot-find-typeDefinition)
              ("C-c l i" . eglot-find-implementation))
  :config
  ;; Use ty for Python. add-to-list puts this entry first, so Eglot uses it
  ;; even when another server such as basedpyright is installed.
  (add-to-list 'eglot-server-programs
               '((python-mode python-ts-mode) "ty" "server"))
  (add-to-list 'eglot-server-programs
               '((jsonnet-ts-mode :language-id "jsonnet") "jsonnet-language-server"))
  (add-to-list 'eglot-server-programs
               '(((js-ts-mode :language-id "javascript")
                  (typescript-ts-mode :language-id "typescript")
                  (tsx-ts-mode :language-id "typescriptreact"))
                 "tsc" "--lsp" "--stdio"))
  (add-to-list 'eglot-server-programs
               '((mhtml-ts-mode :language-id "html")
                 "vscode-html-language-server" "--stdio"))

  ;; Format on save, but only with servers that can format: some, such as
  ;; ty, cannot, and eglot-format-buffer signals an error there.
  (defun my/eglot-format-buffer-on-save ()
    (when (eglot-server-capable :documentFormattingProvider)
      (eglot-format-buffer)))
  (add-hook 'eglot-managed-mode-hook
            (lambda ()
              (if (eglot-managed-p)
                  (add-hook 'before-save-hook #'my/eglot-format-buffer-on-save nil t)
                (remove-hook 'before-save-hook #'my/eglot-format-buffer-on-save t)))))

(use-package server
  :ensure nil
  :custom
  (server-name (format "server-%d" (emacs-pid)))
  :config
  (server-start)
  (setenv "EDITOR" (format "emacsclient -s %s" (shell-quote-argument server-name)))
  (setenv "VISUAL" (getenv "EDITOR")))

(provide 'init)
