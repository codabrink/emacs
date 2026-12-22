;; -*- lexical-binding: t; -*-

;; ==========================================
;; Rust Development Configuration
;; ==========================================

;; 1. Core Rust and Tree-sitter Setup
(use-package rust-mode
  :ensure t
  :init
  ;; Remap standard rust-mode to the Tree-sitter variant if available (Emacs 29+)
  (when (fboundp 'rust-ts-mode)
    (add-to-list 'major-mode-remap-alist '(rust-mode . rust-ts-mode)))
  :config
  ;; Custom settings for rust-mode
  (setq rust-format-on-save t))

;; 2. LSP Support via Eglot (Built-in)
(use-package eglot
  :ensure t
  :bind (:map eglot-mode-map
              ("M->" . eglot-find-typeDefinition))
  :hook
  ((rust-mode . eglot-ensure)
   (rust-ts-mode . eglot-ensure))
  :config
  ;; Performance tweak: increase the amount of data Emacs reads from processes
  (setq read-process-output-max (* 1024 1024)) ;; 1mb
  
  ;; Auto-format code buffer via LSP before saving
  (add-hook 'eglot-managed-mode-hook
            (lambda ()
              (when (derived-mode-p 'rust-mode 'rust-ts-mode)
                (eglot-inlay-hints-mode 1))
              (add-hook 'before-save-hook #'eglot-format nil t))))

(use-package eldoc-box
  :ensure t
  :custom
  (eldoc-box-clear-with-C-g t))

(defvar-local my/eldoc-box-definition-header nil
  "Definition location to display in the current Eldoc box.")
(defvar-local my/eldoc-box-definition-point nil
  "Point at which `my/eldoc-box-definition-header' was computed.")

(defface my/eldoc-box-definition-face
  '((t (:background "#2b2b2b" :foreground "#dcdccc"
        :weight semi-bold :extend t)))
  "Face for the definition path shown in Eldoc boxes.")

(defun my/eldoc-box-current-definition-header ()
  "Return a header describing the definition at point, if available."
  (condition-case nil
      (let* ((backend (xref-find-backend))
             (identifier (and backend
                              (xref-backend-identifier-at-point backend)))
             (definitions (and identifier
                               (xref-backend-definitions backend identifier))))
        (when definitions
          (propertize
           (mapconcat
            (lambda (item)
              (let ((location (xref-item-location item)))
                (format "%s:%s"
                        (xref-location-group location)
                        (xref-location-line location))))
            (seq-take definitions 5)
            "\n")
           'face 'my/eldoc-box-definition-face)))
    (error nil)))

(defun my/eldoc-box-append-definition-header (&rest _)
  "Add the current definition header after Eldoc updates its popup."
  (when (and my/eldoc-box-definition-header
             (= (point) my/eldoc-box-definition-point)
             (eldoc-box--frame-visible-p))
    (when-let ((doc-buffer (get-buffer eldoc-box--buffer)))
      (let ((documentation (with-current-buffer doc-buffer
                             (buffer-string))))
        (let ((eldoc-box-position-function
               eldoc-box-at-point-position-function))
          (eldoc-box--display
           (concat my/eldoc-box-definition-header
                   "\n\n"
                   documentation)))))))

(defun my/eldoc-box-help-with-definition ()
  "Show Eldoc documentation and the definition location at point."
  (interactive)
  (setq my/eldoc-box-definition-header
        (my/eldoc-box-current-definition-header)
        my/eldoc-box-definition-point (point))
  (unless (eldoc-box--frame-visible-p)
    (eldoc-box-help-at-point))
  (my/eldoc-box-append-definition-header))

(with-eval-after-load 'eldoc-box
  (advice-add 'eldoc-box--help-at-point-async-update :after
              #'my/eldoc-box-append-definition-header)
  (advice-add 'keyboard-quit :before #'eldoc-box-quit-frame))

(with-eval-after-load 'eglot
  (define-key eglot-mode-map (kbd "C-;")
              #'my/eldoc-box-help-with-definition))

(use-package markdown-mode
  :ensure t
  :demand t
  :custom
  (markdown-fontify-code-blocks-natively t))

;; 3. Code Completion (Corfu)
;; Since you use Vertico for minibuffer completion, Corfu is its sister package
;; providing high-performance, lightweight popup completion in the code buffer.
(use-package corfu
  :ensure t
  :init
  (global-corfu-mode)
  :config
  (setq corfu-auto t                 ; Enable auto-completion popups
        corfu-auto-delay 0.1         ; Short delay for snappier popups
        corfu-auto-prefix 1          ; Complete after 1 character
        corfu-quit-no-match 'separator))

;; 4. Inline Diagnostics & Lints (Flymake)
(use-package flymake
  :ensure nil ; Built-in
  :bind (:map flymake-mode-map
              ("M-n" . flymake-goto-next-error)
              ("M-p" . flymake-goto-prev-error)))

(use-package treesit
  :ensure nil ; Built-in
  :config
  ;; Tell Emacs where to download the C sources for compilation
  (setq treesit-language-source-alist
        '((rust "https://github.com/tree-sitter/tree-sitter-rust")))

  ;; Automatically download and compile the grammar if it's missing
  (unless (treesit-ready-p 'rust)
    (treesit-install-language-grammar 'rust)))


(provide 'rust-cfg)
