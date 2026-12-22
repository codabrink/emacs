;; -*- lexical-binding: t; -*-

(use-package expand-region
  :ensure t
  :bind (("C-." . er/expand-region)
         ("C-," . er/contract-region)))

(defun my/isearch-forward-region-or-normal ()
  "Search the active region, or start a normal forward isearch."
  (interactive)
  (if (use-region-p)
      (isearch-forward-thing-at-point)
    (isearch-forward)))

(global-set-key (kbd "C-s") #'my/isearch-forward-region-or-normal)
