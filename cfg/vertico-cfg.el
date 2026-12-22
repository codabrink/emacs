;; -*- lexical-binding: t; -*-

(use-package vertico
  :ensure t
  :init
  (vertico-mode 1)
  :config
  ;; Grow and shrink the minibuffer dynamically
  (setq vertico-resize t
        vertico-count 12))

(use-package orderless
  :ensure t
  :custom
  (completion-styles '(orderless basic))
  (completion-category-overrides '((file (styles orderless basic))))
  (orderless-matching-styles '(orderless-literal orderless-flex)))

(use-package consult
  :ensure t)
