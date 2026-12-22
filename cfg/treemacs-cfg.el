;; -*- lexical-binding: t; -*-

;; Project file tree sidebar
(use-package treemacs
  :defer t
  :bind (("C-c f" . treemacs)
         ("C-c t" . treemacs-select-window))
  :config
  (setq treemacs-width 30)
  (treemacs-resize-icons 16)
  (dolist (face '(treemacs-root-face treemacs-directory-face treemacs-file-face))
    (set-face-attribute face nil :height 0.9))
  (treemacs-project-follow-mode)
  (treemacs-follow-mode))

(defun my/treemacs-no-wrap ()
  "Keep long Treemacs entries on a single line."
  (visual-line-mode -1)
  (setq-local truncate-lines t))

(add-hook 'treemacs-mode-hook #'my/treemacs-no-wrap)

(use-package treemacs-projectile
  :after (treemacs projectile))
